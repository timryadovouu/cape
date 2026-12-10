import AppKit
import AVFoundation
import MediaPlayer

enum MediaSource: String {
    case none, spotify, cmus

    /// How the player writes its own name ("cmus" is lowercase).
    var displayName: String { self == .cmus ? "cmus" : rawValue.capitalized }
}

/// Now-playing info and transport controls.
///
/// Uses Spotify's AppleScript interface when Spotify is running, otherwise
/// falls back to `cmus-remote` if cmus is running. Both avoid private APIs.
///
/// Queries run a process (`osascript` / `cmus-remote`), so they're spent only
/// when something can have changed: Spotify announces every change itself (a
/// slow re-sync catches seeks); cmus can't, so it's asked every couple of
/// seconds — but only while it runs, which a cheap process-table check tells.
/// No player running → no process launched at all. Between queries the view
/// extrapolates the position, so the progress bar still moves smoothly.
final class MediaController: ObservableObject {
    @Published private(set) var source: MediaSource = .none
    @Published private(set) var title: String = ""
    @Published private(set) var artist: String = ""
    @Published private(set) var isPlaying: Bool = false
    /// Playback position (s) as of `positionDate` — the view extrapolates from it
    /// between polls so the progress bar moves smoothly.
    @Published private(set) var position: Double = 0
    @Published private(set) var positionDate = Date()
    @Published private(set) var duration: Double = 0      // s; 0 = unknown
    /// Cover art for the current track — loaded once per track and kept here
    /// (not in the view), so reopening the notch shows it instantly.
    @Published private(set) var artwork: NSImage?

    /// One poll's worth of now-playing info.
    private struct NowPlaying {
        var title = "", artist = ""
        var isPlaying = false
        var position: Double = 0, duration: Double = 0
        var artworkURL: URL?      // Spotify: cover image on its CDN
        var file: String?         // cmus: path of the playing file
        var sampledAt = Date()    // when `position` was true (mid-way through the query)
    }

    private var artworkKey: String?                  // what `artwork` was loaded for
    private var artworkCache: [String: NSImage] = [:]
    private var artworkCacheOrder: [String] = []

    private var timer: Timer?
    private var lastPoll = Date.distantPast
    /// Spotify said it stopped — it's usually quitting (⌘Q): don't script it for
    /// a few seconds. A `tell` sent just as it exits would launch it again.
    private var spotifyQuietUntil = Date.distantPast
    private var cmusPID: pid_t = 0          // last seen, to skip the process-table scan
    private let queue = DispatchQueue(label: "io.cape.media")
    private lazy var cmusRemote = Self.findCmusRemote()

    /// Whether this instance may take media keys / Now Playing (not in the
    /// screenshot tool, which runs beside the real app and must never steer playback).
    private let mediaKeys: Bool

    /// Music in Cape (Settings › Media; the Media tab's switch). Off, Spotify and
    /// cmus aren't asked anything and nothing is shown — but the media keys still
    /// reach cmus (see `updateKeysOnly`).
    var tracking = true {
        didSet {
            guard tracking != oldValue else { return }
            cmusKeysOnly = false
            lastTrackKey = nil              // back on: like a launch, no "new track" strip
            if tracking { poll() } else { publish(.none, NowPlaying()) }
        }
    }
    /// Music is off and cmus runs (Spotify doesn't): Cape holds Now Playing only
    /// to pass F7 / F8 / F9 on to `cmus-remote`, without reading what plays.
    private var cmusKeysOnly = false

    /// A different track started playing (not the first one seen after launch,
    /// and not a pause / resume) — for the strip under the brow.
    var onTrackChange: (() -> Void)?
    private var lastTrackKey: String?

    init(mediaKeys: Bool = true) {
        self.mediaKeys = mediaKeys
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        // Spotify posts this the instant playback changes — no polling lag on ⏯.
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.spotify.client.PlaybackStateChanged"),
            object: nil, queue: .main) { [weak self] note in self?.spotifyChanged(note.userInfo) }
        // A player opening or quitting changes the source right away.
        let ws = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                guard let self, app?.bundleIdentifier == "com.spotify.client" else { return }
                if note.name == NSWorkspace.didLaunchApplicationNotification {
                    self.spotifyStartingUntil = Date().addingTimeInterval(20)
                }
                self.poll()
            }
        }
        if mediaKeys { setupMediaKeys() }
        poll()
    }

    // MARK: - Polling

    private var spotifyRunning: Bool {
        NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == "com.spotify.client" }
    }

    /// Spotify just opened. It answers nothing until it has loaded, and its
    /// "Paused" notice for the track it brings back isn't a query (see
    /// `spotifyChanged`) — so for a while it's asked every 2 s, until it shows,
    /// instead of at the paused pace of 30 s.
    private var spotifyStartingUntil = Date.distantPast

    /// The Media tab is on screen. Spotify announces play, pause and a new track,
    /// but not a seek (or ⏮ back to the start of the same track) — so while its
    /// progress bar can be seen, Spotify is asked every 10 s instead of every
    /// 15–30, and once right away when the tab opens.
    var panelVisible = false {
        didSet { if panelVisible && !oldValue { poll() } }
    }

    /// Every second, but cheap: decides whether a real query is due.
    private func tick() {
        guard tracking else { updateKeysOnly(); return }
        let interval: TimeInterval
        if spotifyRunning {
            let starting = source != .spotify && Date() < spotifyStartingUntil
            interval = starting ? 2 : panelVisible ? 10 : (isPlaying ? 15 : 30)   // it notifies us; this only re-syncs
        } else if cmusRemote != nil, cmusRunning() {
            interval = isPlaying ? 2 : 6        // no notifications from cmus
        } else {
            if source != .none { publish(.none, NowPlaying()) }
            return
        }
        if Date().timeIntervalSince(lastPoll) >= interval { poll() }
    }

    /// Is a `cmus` process running? A few syscalls — no process launched.
    private func cmusRunning() -> Bool {
        var name = [CChar](repeating: 0, count: 64)
        func isCmus(_ pid: pid_t) -> Bool {
            proc_name(pid, &name, UInt32(name.count)) > 0 && String(cString: name) == "cmus"
        }
        if cmusPID > 0, isCmus(cmusPID) { return true }
        let count = proc_listallpids(nil, 0)
        guard count > 0 else { return false }
        var pids = [pid_t](repeating: 0, count: Int(count) + 64)
        let n = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<pid_t>.size))
        cmusPID = pids.prefix(Int(max(0, n))).first { $0 > 0 && isCmus($0) } ?? 0
        return cmusPID > 0
    }

    /// Spotify's own notice of a change. Only a track that started playing is
    /// worth a query (for its cover). A pause is taken from the notice itself,
    /// and "Stopped" — what quitting posts — sends no script at all: Spotify is
    /// on its way out, and a `tell` landing after it's gone relaunches it.
    private func spotifyChanged(_ info: [AnyHashable: Any]?) {
        switch info?["Player State"] as? String {
        case "Playing":
            poll()
        case "Paused":
            lastPoll = Date()
            guard source == .spotify else { return }
            if let p = info?["Playback Position"] as? Double { position = p }
            positionDate = Date()
            isPlaying = false
            updateNowPlaying()
        default:
            spotifyQuietUntil = Date().addingTimeInterval(5)
            poll()                      // cmus, if it plays — or nothing
        }
    }

    private func poll() {
        guard tracking else { return }
        lastPoll = Date()
        let spotify = spotifyRunning && Date() >= spotifyQuietUntil
        let remote = cmusRemote
        queue.async { [weak self] in
            guard let self else { return }
            // The player measured its position somewhere during the query (which
            // takes 0.1–0.3 s) — date it to the middle, not to when we got it.
            func stamped(_ info: NowPlaying, since start: Date) -> NowPlaying {
                var i = info
                i.sampledAt = start.addingTimeInterval(Date().timeIntervalSince(start) / 2)
                return i
            }
            let start = Date()
            if spotify, let info = self.readSpotify() {
                self.publish(.spotify, stamped(info, since: start))
            } else if let remote, let info = self.readCmus(remote) {
                self.publish(.cmus, stamped(info, since: start))
            } else {
                self.publish(.none, NowPlaying())
            }
        }
    }

    private func publish(_ source: MediaSource, _ info: NowPlaying) {
        DispatchQueue.main.async {
            // A query still on its way when music was switched off.
            guard self.tracking || source == .none else { return }
            // Keep the bar gliding: while the same track keeps playing, a reading
            // within ~1.5 s of where we already are is just query jitter (or cmus's
            // whole-second position) — only re-anchor on a real jump (seek, pause,
            // new track). Re-anchoring every poll made the bar hop back a little.
            let sameTrack = source == self.source && info.title == self.title && info.artist == self.artist
            if !info.title.isEmpty {
                let key = "\(source.rawValue)|\(info.title)|\(info.artist)"
                if let last = self.lastTrackKey, last != key, info.isPlaying { self.onTrackChange?() }
                self.lastTrackKey = key
            }
            let predicted = self.position + (self.isPlaying ? info.sampledAt.timeIntervalSince(self.positionDate) : 0)
            let smooth = sameTrack && info.isPlaying && self.isPlaying && abs(info.position - predicted) < 1.5
            if !smooth {
                self.position = info.position
                self.positionDate = info.sampledAt
            }
            self.source = source
            self.title = info.title
            self.artist = info.artist
            self.isPlaying = info.isPlaying
            self.duration = info.duration
            self.updateArtwork(for: info)
            self.updateNowPlaying()
        }
    }

    // MARK: - Media keys (cmus)

    /// Media keys (F7 / F8 / F9, AirPods taps) go to macOS's "Now Playing" app.
    /// Spotify registers itself; cmus, a terminal program, can't — so while cmus
    /// is the source, Cape claims Now Playing and forwards the commands to
    /// `cmus-remote`. (It also puts the cmus track in Control Center.)
    private func setupMediaKeys() {
        let c = MPRemoteCommandCenter.shared()
        /// `keysOnly`: also with music off (play / pause need to know the state,
        /// which isn't read then — so only ⏯, ⏭ and ⏮ go through).
        func handle(_ command: MPRemoteCommand, keysOnly: Bool = true,
                    _ action: @escaping (MediaController) -> Void) {
            command.addTarget { [weak self] _ in
                guard let self, self.source == .cmus || (keysOnly && self.cmusKeysOnly) else {
                    return .noActionableNowPlayingItem
                }
                action(self)
                return .success
            }
        }
        handle(c.togglePlayPauseCommand) { $0.playPause() }
        handle(c.playCommand, keysOnly: false) { if !$0.isPlaying { $0.playPause() } }
        handle(c.pauseCommand, keysOnly: false) { if $0.isPlaying { $0.playPause() } }
        handle(c.nextTrackCommand) { $0.next() }
        handle(c.previousTrackCommand) { $0.previous() }
        c.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self, self.source == .cmus,
                  let e = event as? MPChangePlaybackPositionCommandEvent else { return .noActionableNowPlayingItem }
            self.seek(to: e.positionTime)
            return .success
        }
    }

    private var claimsNowPlaying = false

    /// Music off: hold Now Playing while cmus runs and Spotify doesn't (Spotify
    /// takes the keys itself), so F7–F9 reach cmus. Control Center shows just
    /// "cmus" — the track isn't read.
    private func updateKeysOnly() {
        guard mediaKeys else { return }
        let want = cmusRemote != nil && !spotifyRunning && cmusRunning()
        guard want != cmusKeysOnly else { return }
        cmusKeysOnly = want
        let center = MPNowPlayingInfoCenter.default()
        if want {
            center.nowPlayingInfo = [MPMediaItemPropertyTitle: "cmus"]
            center.playbackState = .paused
            claimsNowPlaying = true
        } else if claimsNowPlaying {
            center.nowPlayingInfo = nil
            center.playbackState = .stopped
            claimsNowPlaying = false
        }
    }

    private func updateNowPlaying() {
        guard mediaKeys, !cmusKeysOnly else { return }    // music off: `updateKeysOnly` holds it
        let center = MPNowPlayingInfoCenter.default()
        guard source == .cmus else {
            if claimsNowPlaying {           // hand Now Playing back (e.g. to Spotify)
                center.nowPlayingInfo = nil
                center.playbackState = .stopped
                claimsNowPlaying = false
            }
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: title,
            MPMediaItemPropertyArtist: artist,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime:
                position + (isPlaying ? Date().timeIntervalSince(positionDate) : 0),
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]
        if let art = artwork {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: art.size) { _ in art }
        }
        center.nowPlayingInfo = info
        center.playbackState = isPlaying ? .playing : .paused
        claimsNowPlaying = true
    }

    // MARK: - Artwork

    /// Load cover art when the track changes: Spotify's image URL, or for cmus a
    /// cover file in the album folder / the art embedded in the audio file.
    private func updateArtwork(for info: NowPlaying) {
        let key = info.artworkURL?.absoluteString ?? info.file.map { ($0 as NSString).deletingLastPathComponent + "|" + $0 }
        guard key != artworkKey else { return }
        artworkKey = key
        guard let key else { artwork = nil; return }
        if let cached = artworkCache[key] { artwork = cached; return }
        artwork = nil
        Task { [weak self] in
            var image: NSImage?
            if let url = info.artworkURL {
                if let (data, _) = try? await URLSession.shared.data(from: url) { image = NSImage(data: data) }
            } else if let file = info.file {
                image = Self.folderCover(for: file)
                if image == nil { image = await Self.embeddedCover(for: file) }
            }
            await MainActor.run {
                guard let self, self.artworkKey == key else { return }   // track changed meanwhile
                if let image { self.cache(image, for: key) }
                self.artwork = image
                self.updateNowPlaying()     // cover into Control Center too (cmus)
            }
        }
    }

    private func cache(_ image: NSImage, for key: String) {
        artworkCache[key] = image
        artworkCacheOrder.removeAll { $0 == key }
        artworkCacheOrder.append(key)
        if artworkCacheOrder.count > 20 { artworkCache[artworkCacheOrder.removeFirst()] = nil }
    }

    /// The album's cover image for a track: cover / folder / front / album
    /// .jpg|.jpeg|.png (any case) in the track's folder, else the biggest image
    /// there (catches "Album Name.jpg", or a "cover" typed with a Cyrillic "о").
    /// A track inside "Disc 1" / "CD2" also looks in the album folder above it.
    /// cmus names a track of a one-file album with a cue sheet
    /// `cue:///path/Album.cue/3` — that resolves to the cue's folder.
    private static func folderCover(for file: String) -> NSImage? {
        var path = file
        if path.hasPrefix("cue://") {
            path = (String(path.dropFirst(6)) as NSString).deletingLastPathComponent   // drop the track number
        }
        let dir = (path as NSString).deletingLastPathComponent
        if let img = cover(in: dir) { return img }
        let folder = (dir as NSString).lastPathComponent.lowercased()
        if ["disc", "disk", "cd"].contains(where: { folder.hasPrefix($0) }) {
            return cover(in: (dir as NSString).deletingLastPathComponent)
        }
        return nil
    }

    private static func cover(in dir: String) -> NSImage? {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: dir) else { return nil }
        let exts = ["jpg", "jpeg", "png"]
        let images = names.filter { exts.contains(($0 as NSString).pathExtension.lowercased()) }
        func load(_ name: String) -> NSImage? { NSImage(contentsOfFile: (dir as NSString).appendingPathComponent(name)) }
        for base in ["cover", "folder", "front", "album"] {
            if let name = images.first(where: { ($0 as NSString).deletingPathExtension.lowercased() == base }),
               let img = load(name) { return img }
        }
        let size = { (name: String) -> Int in
            ((try? FileManager.default.attributesOfItem(atPath: (dir as NSString).appendingPathComponent(name)))?[.size]
                as? NSNumber)?.intValue ?? 0
        }
        return images.max { size($0) < size($1) }.flatMap(load)
    }

    /// Art embedded in the audio file's tags (ID3 / MP4), if any.
    private static func embeddedCover(for file: String) async -> NSImage? {
        let asset = AVURLAsset(url: URL(fileURLWithPath: file))
        guard let items = try? await asset.load(.commonMetadata) else { return nil }
        for item in items where item.commonKey == .commonKeyArtwork {
            if let data = try? await item.load(.dataValue), let img = NSImage(data: data) { return img }
        }
        return nil
    }

    // MARK: - Spotify

    private func readSpotify() -> NowPlaying? {
        // Guard with `is running` *inside* the script: reading that property never
        // launches Spotify, and the `tell` only runs while it's alive — so quitting
        // Spotify (⌘Q) can't be relaunched by our poll. Single-line `to return`
        // form — the multi-line variant fails to parse via `osascript -e`. The "\t"
        // below is a real tab char in the source. Position goes out as whole
        // milliseconds so a locale's decimal comma can't garble it.
        let basic = "if application \"Spotify\" is running then tell application \"Spotify\" to return (player state as text)"
            + " & \"\t\" & (name of current track) & \"\t\" & (artist of current track)"
        let full = basic
            + " & \"\t\" & ((round (player position * 1000)) as text)"
            + " & \"\t\" & ((duration of current track) as text)"
            + " & \"\t\" & (artwork url of current track)"
        // If a Spotify build lacks one of the extra fields, fall back to the basics
        // rather than losing the player entirely.
        guard let out = Self.runOSA(full) ?? Self.runOSA(basic) else { return nil }
        let parts = out.components(separatedBy: "\t")
        guard parts.count >= 3 else { return nil }
        var info = NowPlaying(title: parts[1], artist: parts[2], isPlaying: parts[0] == "playing")
        if parts.count >= 6 {
            info.position = (Double(parts[3]) ?? 0) / 1000
            info.duration = (Double(parts[4]) ?? 0) / 1000
            info.artworkURL = URL(string: parts[5])
        }
        return info
    }

    // MARK: - cmus

    private func readCmus(_ remote: String) -> NowPlaying? {
        guard let out = Self.run(remote, ["-Q"]) else { return nil }
        var info = NowPlaying()
        for line in out.components(separatedBy: "\n") {
            if line.hasPrefix("status ") { info.isPlaying = line.dropFirst(7) == "playing" }
            else if line.hasPrefix("tag title ") { info.title = String(line.dropFirst(10)) }
            else if line.hasPrefix("tag artist ") { info.artist = String(line.dropFirst(11)) }
            else if line.hasPrefix("duration ") { info.duration = Double(line.dropFirst(9)) ?? 0 }
            else if line.hasPrefix("position ") { info.position = Double(line.dropFirst(9)) ?? 0 }
            else if line.hasPrefix("file ") {
                info.file = String(line.dropFirst(5))
                if info.title.isEmpty { info.title = (line as NSString).lastPathComponent }
            }
        }
        if info.title.isEmpty && info.artist.isEmpty { return nil }
        return info
    }

    // MARK: - Controls

    func playPause() { control(spotify: "playpause", cmus: ["-u"]) }
    func next() { control(spotify: "next track", cmus: ["-n"]) }
    func previous() { control(spotify: "previous track", cmus: ["-r"]) }

    /// Jump to `seconds` into the track (whole seconds — locale-proof).
    func seek(to seconds: Double) {
        let s = max(0, Int(seconds.rounded()))
        position = Double(s)          // move the bar right away
        positionDate = Date()
        control(spotify: "set player position to \(s)", cmus: ["-k", "\(s)"])
    }

    private func control(spotify: String, cmus: [String]) {
        let src = cmusKeysOnly ? .cmus : source
        let remote = cmusRemote
        queue.async { [weak self] in
            switch src {
            case .spotify: _ = Self.runOSA("if application \"Spotify\" is running then tell application \"Spotify\" to \(spotify)")
            case .cmus: if let remote { _ = Self.run(remote, cmus) }
            case .none: break
            }
            DispatchQueue.main.async { self?.poll() }
        }
    }

    // MARK: - Process helpers

    private static func runOSA(_ script: String) -> String? {
        run("/usr/bin/osascript", ["-e", script])
    }

    private static func run(_ path: String, _ args: [String]) -> String? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = args
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do { try process.run() } catch { return nil }
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func findCmusRemote() -> String? {
        let candidates = ["/opt/homebrew/bin/cmus-remote",
                          "/usr/local/bin/cmus-remote",
                          "/usr/bin/cmus-remote"]
        return candidates.first { FileManager.default.isExecutableFile(atPath: $0) }
    }
}
