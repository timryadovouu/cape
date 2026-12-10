import AppKit
import Combine
import SwiftUI

/// A panel that can become the key window without activating the whole app.
final class NotchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// NSHostingView that accepts the first mouse click, so buttons in the expanded
/// panel work on the first click without focusing the window first.
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    required init(rootView: Content) { super.init(rootView: rootView) }
    required init?(coder: NSCoder) { fatalError() }
}

/// Owns the brow window: positions it over the notch and expands/collapses it
/// based on the cursor position (hover over the notch).
final class NotchController {
    private let panel: NotchPanel
    private let state: NotchState
    private let modules: AppModules
    private var metrics: NotchMetrics
    private var hosting: FirstMouseHostingView<NotchRootView>!
    private var pollTimer: Timer?
    private var mouseMonitors: [Any] = []
    private var screenObserver: NSObjectProtocol?
    private var tourObserver: NSObjectProtocol?
    private var shortcutsSub: AnyCancellable?
    private var expandedSub: AnyCancellable?
    private var voiceSub: AnyCancellable?
    private var noticeHide: DispatchWorkItem?

    private let windowWidth: CGFloat = 640
    // Tall enough to hold the expanded panel in its "tall" (Tasks-grown) size.
    private let windowHeight: CGFloat = 480

    init(modules: AppModules) {
        self.modules = modules
        self.metrics = .current()
        self.state = NotchState(settings: modules.settings)

        panel = NotchPanel(
            contentRect: NSRect(x: 0, y: 0, width: windowWidth, height: windowHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isMovable = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        let hosting = FirstMouseHostingView(rootView: makeRootView())
        hosting.frame = panel.contentView!.bounds
        hosting.autoresizingMask = [.width, .height]
        panel.contentView = hosting
        self.hosting = hosting

        modules.buffer.onNewItem = { [weak self] _ in
            self?.state.flashCopy()
        }
        modules.buffer.onQRCodes = { [weak self] codes in self?.state.flashQR(codes) }
        modules.buffer.onSkippedCopy = { [weak self] in self?.secureCopySkipped() }
        state.toggleSecureMode = { [weak self] in self?.toggleSecureMode() }
        state.openMediaTab = { [weak self] in self?.openMediaTab() }
        modules.media.onTrackChange = { [weak self] in self?.trackChanged() }
        modules.shell.onDone = { [weak self] done in self?.commandFinished(done) }
        modules.pomodoro.onPhaseChange = { [weak self] phase in
            self?.state.flashPhase(phase)
        }
        modules.power.onPluggedIn = { [weak self] level in
            guard let self, self.modules.settings.showCharging else { return }
            self.state.flashCharging(level)
        }
        modules.todo.onReminder = { [weak self] _ in self?.reminderRang() }
        state.lookUpIP = { [weak self] in self?.lookUpIP() }
        // Dictation without a model: the strip under the brow, with ⬇ to download.
        modules.voice.onNeedsModel = { [weak self] in self?.showVoiceNotice() }
        // Dictation's text is on the clipboard: the copy flash, every time — even
        // when the buffer doesn't keep it (Secure Mode, the same text again).
        modules.voice.onCopied = { [weak self] in self?.state.flashCopy(evenInSecureMode: true) }
        voiceSub = modules.voice.$status.sink { [weak self] status in
            DispatchQueue.main.async { self?.voiceStatusChanged(status) }
        }
        modules.updater.onUpdateFound = { [weak self] version in self?.state.flashUpdate(version) }
        // CPU / RAM are measured only while the open notch shows them.
        expandedSub = state.$expanded.removeDuplicates().sink { [weak self] open in
            self?.modules.system.setActive(open)
        }
        // Global tool shortcuts — (re)registered whenever they change in Settings.
        // …and whenever a tool is switched on or off there (off: not registered).
        shortcutsSub = modules.settings.$toolShortcuts
            .combineLatest(modules.settings.$disabledTools)
            .sink { [weak self] map, _ in
                DispatchQueue.main.async { self?.registerToolShortcuts(map) }
            }

        positionWindow()
        panel.orderFrontRegardless()
        startTracking()

        // Displays changed (external monitor/TV connected, arrangement or primary
        // display changed) shifts global coordinates and can strand the brow on the
        // wrong screen — re-anchor to the built-in notch screen whenever that happens.
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main) { [weak self] _ in self?.screensChanged() }

        // The welcome tour: on a fresh install, and on demand from Settings › Tips.
        tourObserver = NotificationCenter.default.addObserver(
            forName: .capeShowTour, object: nil, queue: .main) { [weak self] _ in self?.startTour() }
        if Tour.shouldShowOnLaunch {
            Tour.applyFirstLaunchDefaults(modules)       // all on; the tour's last step offers to turn off
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.startTour() }
        }
    }

    deinit {
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        if let tourObserver { NotificationCenter.default.removeObserver(tourObserver) }
        mouseMonitors.forEach(NSEvent.removeMonitor)
    }

    private func makeRootView() -> NotchRootView {
        NotchRootView(state: state, pomodoro: modules.pomodoro,
                      media: modules.media, claude: modules.claude,
                      settings: modules.settings, todo: modules.todo,
                      modules: modules, metrics: metrics)
    }

    private func screensChanged() {
        metrics = .current()               // re-find the built-in notch screen
        hosting.rootView = makeRootView()  // pick up the new notch size, if any
        positionWindow()                   // re-anchor to that screen's current coords
    }

    private func positionWindow() {
        let f = metrics.screenFrame
        let x = metrics.centerX - windowWidth / 2
        // Push the top a few points above the screen edge so the black fully
        // covers the very top rows (no thin menu-bar line showing through).
        let y = f.maxY - windowHeight + NotchRootView.topOvershoot
        panel.setFrame(NSRect(x: x, y: y, width: windowWidth, height: windowHeight), display: true)
    }

    // MARK: - Hover tracking

    private func startTracking() {
        // React to the mouse moving — over other apps (global monitor) and over
        // our own windows (local) — instead of checking 50 times a second.
        let mask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: { [weak self] _ in
            self?.updateHover()
        }) { mouseMonitors.append(global) }
        if let local = NSEvent.addLocalMonitorForEvents(matching: mask, handler: { [weak self] event in
            self?.updateHover()
            return event
        }) { mouseMonitors.append(local) }
        panel.acceptsMouseMovedEvents = true
        // Things also change under a still cursor — the grace period after a tap
        // ends, the Media hover delay runs out, an island appears — so a slow
        // check covers those.
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.updateHover()
        }
        RunLoop.main.add(t, forMode: .common)
        pollTimer = t
    }

    /// Notch trigger zone (slightly enlarged), in screen coordinates.
    /// The zone extends above the screen's top edge so that pressing the cursor
    /// right to the top (y == screen max, which `NSRect.contains` treats as the
    /// exclusive upper bound) still counts as hovering the notch.
    private var notchZone: NSRect {
        let f = metrics.screenFrame
        let w = metrics.notchWidth + 24
        let bottom = f.maxY - metrics.notchHeight - 2
        return NSRect(x: metrics.centerX - w / 2, y: bottom, width: w, height: f.maxY - bottom + 40)
    }

    /// Expanded panel zone (with margin), in screen coordinates.
    private var expandedZone: NSRect {
        let f = metrics.screenFrame
        let pad: CGFloat = 12
        let w = NotchRootView.panelWidth + pad * 2
        let bottom = f.maxY - NotchRootView.expandedHeight(state.tall) - pad
        return NSRect(x: metrics.centerX - w / 2, y: bottom, width: w, height: f.maxY - bottom + 40)
    }

    /// Open the notch on the tour's first step; it stays open until the tour ends.
    private func startTour() {
        state.claudePeek = false
        state.tourStep = 0          // set first: it keeps the notch open
        expand()
        state.tall = true           // room for the tab and the explanation
        Tour.show(0, state: state, settings: modules.settings)
        panel.ignoresMouseEvents = false
    }

    private func updateHover() {
        // The tour keeps the notch open (and clickable) whatever the cursor does.
        if state.tourStep != nil {
            if !state.expanded { expand() }
            panel.ignoresMouseEvents = false
            return
        }
        let mouse = NSEvent.mouseLocation
        if state.expanded {
            if Date() < state.holdUntil { return }    // grace period after a grabber tap
            if !expandedZone.contains(mouse) { collapse() }
            return
        }
        // Clawd looks toward the cursor.
        if !modules.claude.clawds.isEmpty {
            let dx = mouse.x - (metrics.centerX + metrics.notchWidth / 2 + claudeIslandW / 2)
            let look = dx < -30 ? -1 : (dx > 30 ? 1 : 0)
            if look != state.clawdLook { state.clawdLook = look }
        }
        // Collapsed: hovering the running timer pill reveals its inline controls
        // (pause / next / cancel) and makes them clickable — without expanding.
        if let zone = pomodoroControlZone(), zone.contains(mouse) {
            if !state.pomodoroControls { state.pomodoroControls = true }
            panel.ignoresMouseEvents = false
            return
        }
        if state.pomodoroControls { state.pomodoroControls = false }
        // Hovering the Claude island drops the sessions list down from it; it stays
        // while the cursor is over the island or the list.
        if state.claudePeek {
            // Sliding left from the Claude island along the brow, over the camera,
            // opens the full panel — the list itself hangs below the brow.
            let f = metrics.screenFrame
            if mouse.y > f.maxY - metrics.notchHeight + 2,
               mouse.x < metrics.centerX + metrics.notchWidth / 2,
               mouse.x > metrics.centerX - metrics.notchWidth / 2 {
                state.claudePeek = false
                expand()
                return
            }
            if let zone = claudePeekZone(), zone.contains(mouse) {
                panel.ignoresMouseEvents = false
                return
            }
            state.claudePeek = false
        }
        // The dictation strip: its ⬇ and ✕ take clicks.
        if let zone = voiceNoticeZone(), zone.contains(mouse) {
            panel.ignoresMouseEvents = false
            return
        }
        // Secure Mode's strip: stays while hovered; "enabled" takes the click (off).
        if let zone = secureZone(), zone.contains(mouse) {
            if !secureHovered {
                secureHovered = true
                secureHide?.cancel()
            }
            panel.ignoresMouseEvents = false
            return
        }
        if secureHovered {
            secureHovered = false
            hideSecureNote(after: 1.5)
        }
        // The Get my IP strip: stays while hovered, a click copies the IP.
        if let zone = myIPZone(), zone.contains(mouse) {
            if !myIPHovered {
                myIPHovered = true
                myIPHide?.cancel()
            }
            panel.ignoresMouseEvents = false
            return
        }
        if myIPHovered {
            myIPHovered = false
            if state.myIP != .loading { hideMyIP(after: 1.5) }
        }
        // The `cape done` strip stays while hovered, and takes the click.
        if let zone = shellDoneZone(), zone.contains(mouse) {
            if !shellDoneHovered {
                shellDoneHovered = true
                shellDoneHide?.cancel()
            }
            panel.ignoresMouseEvents = false
            return
        }
        if shellDoneHovered {
            shellDoneHovered = false
            hideShellDone(after: 1.5)
        }
        // The new-track strip stays while hovered, and takes the click (Media).
        if let zone = trackZone(), zone.contains(mouse) {
            if !trackHovered {
                trackHovered = true
                trackHide?.cancel()
            }
            panel.ignoresMouseEvents = false
            return
        }
        if trackHovered {
            trackHovered = false
            hideTrackStrip(after: 1.5)
        }
        // The reminder strip: hovering shows ✓ / ⏰ (and keeps it from sliding away).
        if let zone = reminderStripZone(), zone.contains(mouse) {
            if !state.reminderHover {
                state.reminderHover = true
                reminderRest?.cancel()
            }
            panel.ignoresMouseEvents = false
            return
        }
        if state.reminderHover {
            state.reminderHover = false
            restReminder(after: 5)
        }
        if let zone = claudeIslandZone(), zone.contains(mouse) {
            state.claudePeek = true
            panel.ignoresMouseEvents = false
            return
        }
        // The music island (left of the camera): a click toggles play / pause
        // (handled by the view); resting on it a moment opens Media — unless it
        // was just clicked.
        if let zone = mediaIslandZone(), zone.contains(mouse) {
            panel.ignoresMouseEvents = false
            let since = mediaHoverStart ?? Date()
            mediaHoverStart = since
            if modules.settings.openMediaOnHover, !state.mediaIslandClicked,
               Date().timeIntervalSince(since) > 0.45 {
                expand(to: .media)
            }
            return
        }
        mediaHoverStart = nil
        state.mediaIslandClicked = false
        if notchZone.contains(mouse) {
            expand()
        } else {
            panel.ignoresMouseEvents = true
        }
    }

    // MARK: - Dictation strip

    private func showVoiceNotice() {
        state.voiceNoticeReady = false
        noticeHide?.cancel()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.voiceNotice = true }
    }

    /// It stays until its ✕ or the model is ready — then it says so and goes.
    private func voiceStatusChanged(_ status: VoiceDictation.Status) {
        guard state.voiceNotice else { return }
        switch status {
        case .downloading, .loading:
            noticeHide?.cancel()
        case .idle where modules.voice.modelDownloaded:
            state.voiceNoticeReady = true
            hideVoiceNotice(after: 2.5)
        default:
            break                                 // a failed download: the ⬇ is back
        }
    }

    private func hideVoiceNotice(after seconds: TimeInterval) {
        noticeHide?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self?.state.voiceNotice = false }
        }
        noticeHide = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// The strip under the brow (for its ⬇ button).
    private func voiceNoticeZone() -> NSRect? {
        guard state.voiceNotice, !state.expanded else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let bottom = f.maxY - metrics.notchHeight - NotchRootView.topOvershoot - VoiceNoticePanel.height - 10
        return NSRect(x: left - 10, y: bottom, width: right - left + 20, height: f.maxY - bottom + 40)
    }

    // MARK: - `cape done` strip

    private var shellDoneHide: DispatchWorkItem?
    private var shellDoneHovered = false

    private func showShellDone(_ done: ShellIntegration.Done) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            state.shellDone = ShellDone(ok: done.ok, command: done.command, seconds: done.seconds, app: done.app)
        }
        if !shellDoneHovered { hideShellDone(after: 3) }
    }

    private func hideShellDone(after seconds: TimeInterval) {
        shellDoneHide?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self?.state.shellDone = nil }
        }
        shellDoneHide = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// The strip itself, below the brow — hovering the brow above it still
    /// opens the notch.
    private func shellDoneZone() -> NSRect? {
        guard state.shellDone != nil, !state.expanded, !state.voiceNotice, !state.claudePeek,
              !(state.myIP != nil && state.myIPInStrip) else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let top = f.maxY - metrics.notchHeight
        let bottom = top - ShellDoneStrip.height - 6
        return NSRect(x: left - 6, y: bottom, width: right - left + 12, height: top - bottom)
    }

    // MARK: - Secure Mode

    private var secureHide: DispatchWorkItem?
    private var secureHovered = false
    /// The first copy since Secure Mode came on has said so; the rest go by
    /// quietly. Not kept: after a launch the first copy says it again.
    private var secureHintShown = false
    private static let secureFlashSeconds: TimeInterval = 2.2
    private static let secureHintSeconds: TimeInterval = 3

    /// Its shortcut, the lock in the Buffer tab, or a click on the "enabled" strip.
    private func toggleSecureMode() {
        let on = !modules.settings.secureMode
        modules.settings.secureMode = on
        secureHintShown = false
        // What's on the clipboard now was copied while it was on: not saved later either.
        if !on { modules.buffer.skipCurrentClipboard() }
        // Open, the Buffer tab's lock shows it; the padlock and strip are for the closed brow.
        guard !state.expanded else { return }
        state.flashSecure(on ? .locking : .opening, duration: Self.secureFlashSeconds)
        showSecureNote(on ? .enabled : .disabled, for: Self.secureFlashSeconds)
    }

    /// Secure Mode let a copy go by. Only the first one says so — the same lock
    /// and "enabled" strip as turning it on (with the brow closed — open, it
    /// waits for the next copy).
    private func secureCopySkipped() {
        guard !secureHintShown, !state.expanded else { return }
        secureHintShown = true
        state.flashSecure(.locking, duration: Self.secureHintSeconds)
        showSecureNote(.enabled, for: Self.secureHintSeconds)
    }

    private func showSecureNote(_ note: NotchState.SecureNote, for seconds: TimeInterval) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.secureNote = note }
        if secureHovered { secureHide?.cancel() } else { hideSecureNote(after: seconds) }
    }

    private func hideSecureNote(after seconds: TimeInterval) {
        secureHide?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self?.state.secureNote = nil }
        }
        secureHide = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// The strip itself, below the brow.
    private func secureZone() -> NSRect? {
        guard state.secureNote != nil, !state.expanded, !state.voiceNotice, !state.claudePeek else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let top = f.maxY - metrics.notchHeight
        let bottom = top - SecureStrip.height - 6
        return NSRect(x: left - 6, y: bottom, width: right - left + 12, height: top - bottom)
    }

    // MARK: - New track

    private var trackHide: DispatchWorkItem?
    private var trackHovered = false

    /// A different track started playing: its name under the brow for a few
    /// seconds — if that's on (Settings › Media) and the notch is closed.
    private func trackChanged() {
        guard modules.settings.showTrackChange, modules.settings.isEnabled(.media), !state.expanded else { return }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.trackStrip = true }
        if trackHovered { trackHide?.cancel() } else { hideTrackStrip(after: 3) }
    }

    private func hideTrackStrip(after seconds: TimeInterval) {
        trackHide?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self?.state.trackStrip = false }
        }
        trackHide = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// The music island's click (with "click to play / pause" off) or the
    /// new-track strip's: the notch opens on Media.
    private func openMediaTab() {
        trackHide?.cancel()
        state.trackStrip = false
        expand(to: .media)
    }

    /// The strip itself, below the brow — when nothing fresher hangs there.
    private func trackZone() -> NSRect? {
        guard state.trackStrip, !state.expanded, !state.voiceNotice, !state.claudePeek,
              state.secureNote == nil, !(state.myIP != nil && state.myIPInStrip),
              state.shellDone == nil else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let top = f.maxY - metrics.notchHeight
        let bottom = top - TrackStrip.height - 6
        return NSRect(x: left - 6, y: bottom, width: right - left + 12, height: top - bottom)
    }

    // MARK: - Get my IP

    private var myIPHide: DispatchWorkItem?
    private var myIPHovered = false
    private var myIPTask: Task<Void, Never>?

    /// Ask for the public IP. With the notch closed (the shortcut) the answer
    /// hangs under the brow for 4 seconds; open, it shows in the tool's tile.
    private func lookUpIP() {
        myIPHide?.cancel()
        myIPTask?.cancel()
        state.myIPInStrip = !state.expanded
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.myIP = .loading }
        myIPTask = Task { @MainActor [weak self] in
            let result = await IPLookup.fetch()
            guard let self, !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                self.state.myIP = result.map { .found($0) } ?? .failed
            }
            if self.state.myIPInStrip, !self.myIPHovered { self.hideMyIP(after: 4) }
        }
    }

    private func hideMyIP(after seconds: TimeInterval) {
        myIPHide?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self.clearMyIP() }
        }
        myIPHide = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    private func clearMyIP() {
        myIPTask?.cancel()
        state.myIP = nil
        state.myIPInStrip = false
    }

    /// The strip itself, below the brow.
    private func myIPZone() -> NSRect? {
        guard state.myIP != nil, state.myIPInStrip, !state.expanded, !state.voiceNotice,
              !state.claudePeek else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let top = f.maxY - metrics.notchHeight
        let bottom = top - IPStrip.height - 6
        return NSRect(x: left - 6, y: bottom, width: right - left + 12, height: top - bottom)
    }

    // MARK: - Reminder strip

    private var reminderRest: DispatchWorkItem?
    private var reminderReturn: DispatchWorkItem?
    /// How long an unanswered reminder stays before it slides away (only with
    /// "hide it and bring it back" on; otherwise it stays until answered).
    private static let reminderShowSeconds: TimeInterval = 15

    /// A task's strip is down (or would be, were the notch closed).
    private var reminderStripUp: Bool { !modules.todo.ringing.isEmpty && !state.reminderHidden }

    /// A task came due — or one that rang came back: the sound, and the strip.
    private func reminderRang() {
        playReminderSound()
        reminderReturn?.cancel()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.reminderHidden = false }
        restReminder(after: Self.reminderShowSeconds)
    }

    /// With "hide it and bring it back" on: put the strip away in `seconds`
    /// (unless the cursor is on it), and ring again N minutes later while the
    /// task still waits for an answer.
    private func restReminder(after seconds: TimeInterval) {
        reminderRest?.cancel()
        guard modules.settings.reminderRepeat else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.state.reminderHover, !self.modules.todo.ringing.isEmpty else { return }
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { self.state.reminderHidden = true }
            let back = DispatchWorkItem { [weak self] in
                guard let self, !self.modules.todo.ringing.isEmpty else { return }
                self.reminderRang()
            }
            self.reminderReturn = back
            let minutes = TimeInterval(self.modules.settings.reminderRepeatMinutes)
            DispatchQueue.main.asyncAfter(deadline: .now() + minutes * 60, execute: back)
        }
        reminderRest = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// The strip itself, below the brow — when nothing else hangs there.
    private func reminderStripZone() -> NSRect? {
        guard reminderStripUp, !state.expanded, !state.voiceNotice, !state.claudePeek,
              state.shellDone == nil, !(state.myIP != nil && state.myIPInStrip) else { return nil }
        let f = metrics.screenFrame
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeSlotW
        let left = mediaLeftEdge()
        let top = f.maxY - metrics.notchHeight
        let bottom = top - ReminderStrip.height - 6
        return NSRect(x: left - 6, y: bottom, width: right - left + 12, height: top - bottom)
    }

    /// When the cursor came onto the music island (for the open-Media delay).
    private var mediaHoverStart: Date?

    /// The Claude island is out (it takes room on the right)…
    private var claudeIslandVisible: Bool {
        let c = modules.claude
        return modules.settings.trackClaude && (c.anyWorking || c.needsYou || !c.clawds.isEmpty)
    }
    /// …and has sessions to show on hover.
    private var claudeIslandShown: Bool { claudeIslandVisible && !modules.claude.sessions.isEmpty }

    /// Room taken right of the camera before the timer: the Claude island, or the
    /// empty one that keeps the brow symmetric under a strip (dictation, `cape done`,
    /// a reminder).
    private var claudeSlotW: CGFloat {
        claudeIslandVisible ? claudeIslandW
            : (anyStrip && !state.expanded ? NotchRootView.islandWidth : 0)
    }
    /// A strip hangs under the brow (not counting the Claude list).
    private var anyStrip: Bool {
        state.voiceNotice || state.secureNote != nil || (state.myIP != nil && state.myIPInStrip)
            || state.shellDone != nil || state.trackStrip || reminderStripUp
    }

    /// Its width: the dot's island, or wider for three or four Clawds.
    private var claudeIslandW: CGFloat {
        let c = modules.claude
        guard modules.settings.trackClaude, !(c.anyWorking || c.needsYou) else { return NotchRootView.claudeIslandWidth }
        return NotchRootView.claudeIslandWidth(clawds: c.clawds.count)
    }

    /// The small Claude island just right of the camera.
    private func claudeIslandZone() -> NSRect? {
        guard claudeIslandShown else { return nil }
        let f = metrics.screenFrame
        let startX = metrics.centerX + metrics.notchWidth / 2
        let bottom = f.maxY - metrics.notchHeight - 2
        return NSRect(x: startX, y: bottom, width: claudeIslandW, height: f.maxY - bottom + 40)
    }

    /// The island plus the list under it (same geometry as NotchRootView).
    private func claudePeekZone() -> NSRect? {
        guard claudeIslandShown else { return nil }
        let f = metrics.screenFrame
        let c = modules.claude
        let right = metrics.centerX + metrics.notchWidth / 2 + claudeIslandW
        let left = mediaLeftEdge()
        let h = ClaudePeekPanel.height(sessions: c.sessions, permissions: c.permissions)
        let bottom = f.maxY - metrics.notchHeight - NotchRootView.topOvershoot - h - 10
        return NSRect(x: left - 10, y: bottom, width: right - left + 20, height: f.maxY - bottom + 40)
    }

    /// Left end of the collapsed brow (the music island / alert, if any).
    private func mediaLeftEdge() -> CGFloat {
        let notchLeft = metrics.centerX - metrics.notchWidth / 2
        let m = modules.media
        let hasIsland = (m.source != .none || m.isPlaying) && modules.settings.isEnabled(.media)
        if let alert = state.alert { return notchLeft - NotchRootView.alertWidth(alert) }
        // No left island: the open list gets an empty one, mirroring Claude's.
        let strip = state.claudePeek || anyStrip
        return notchLeft - (hasIsland || strip ? NotchRootView.islandWidth : 0)
    }

    /// Screen rect of the collapsed timer pill (grown to include the controls
    /// while shown). The notch stays centered on the camera, so the right
    /// extension always starts at the notch's right edge + the Claude island.
    private func pomodoroControlZone() -> NSRect? {
        guard modules.pomodoro.isActive else { return nil }
        let f = metrics.screenFrame
        let claudeExt: CGFloat = claudeSlotW
        let rightTotal = NotchRootView.timerPillWidth
            + (state.pomodoroControls ? NotchRootView.pomodoroControlsWidth : 0)
        let startX = metrics.centerX + metrics.notchWidth / 2 + claudeExt
        let bottom = f.maxY - metrics.notchHeight - 2
        return NSRect(x: startX - 6, y: bottom,
                      width: rightTotal + 12, height: f.maxY - bottom + 40)
    }

    /// Screen rect of the collapsed music island (equalizer while playing, pause
    /// glyph while paused) — nil when the feature is off in Settings, or the island
    /// isn't shown: no player, an alert is borrowing the left side, or the Media
    /// module is turned off.
    private func mediaIslandZone() -> NSRect? {
        let media = modules.media
        guard media.source != .none || media.isPlaying,
              state.alert == nil,
              modules.settings.isEnabled(.media) else { return nil }
        let f = metrics.screenFrame
        let endX = metrics.centerX - metrics.notchWidth / 2
        let w = NotchRootView.mediaIslandWidth
        let bottom = f.maxY - metrics.notchHeight - 2
        return NSRect(x: endX - w - 6, y: bottom,
                      width: w + 6, height: f.maxY - bottom + 40)
    }

    private func registerToolShortcuts(_ map: [String: Shortcut]) {
        for tool in Tool.allCases {
            if let shortcut = map[tool.rawValue], modules.settings.isToolOn(tool) {
                GlobalHotkeys.shared.register(id: tool.hotkeyID, shortcut) { [weak self] in
                    guard let self else { return }
                    self.modules.run(tool, state: self.state)
                }
            } else {
                GlobalHotkeys.shared.unregister(id: tool.hotkeyID)
            }
        }
    }

    /// `cape done` always flashes; a long command only while its terminal isn't in front.
    private func commandFinished(_ done: ShellIntegration.Done) {
        if done.auto, let app = done.app,
           NSWorkspace.shared.frontmostApplication?.bundleIdentifier == app { return }
        showShellDone(done)
        if modules.settings.shellSound {
            let sound = NSSound(named: done.ok ? "Glass" : "Basso")
            doneChime = sound
            sound?.stop()
            sound?.play()
        }
    }
    private var doneChime: NSSound?

    private var reminderChime: NSSound?
    private func playReminderSound() {
        let s = modules.settings
        guard s.reminderSound else { return }
        let sound = NSSound(named: s.reminderSoundName) ?? NSSound(named: "Ping")
        reminderChime = sound
        sound?.stop()
        sound?.play()
    }

    /// Open the panel — on `module` if given, else on the remembered one.
    private func expand(to module: Module? = nil) {
        guard !state.expanded else { return }
        state.claudePeek = false
        // Opening the notch is a look: the `cape done` strip has done its job.
        shellDoneHide?.cancel()
        shellDoneHovered = false
        state.shellDone = nil
        if state.myIPInStrip { myIPHide?.cancel(); myIPHovered = false; clearMyIP() }
        panel.ignoresMouseEvents = false
        state.prepareForExpand()   // restore last module (or reset after 30 min)
        if let module { state.selectModule(module) }
        state.expanded = true
        // Note: we do NOT make the panel key on hover, so focus doesn't jump away
        // from whatever the user is typing in. `becomesKeyOnlyIfNeeded` lets the
        // Tasks text field take focus only when it's actually clicked.
    }

    private func collapse() {
        guard state.expanded else { return }
        state.claudePeek = false
        state.expanded = false
        state.tall = false          // reset the Tasks grow-toggle on close
        if !state.myIPInStrip { clearMyIP() }   // the answer in the tile goes with the panel
        panel.ignoresMouseEvents = true
    }
}
