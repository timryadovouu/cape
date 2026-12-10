import Foundation
import Combine
import ServiceManagement

/// Persisted app settings (UserDefaults-backed).
final class Settings: ObservableObject {
    // MARK: Buffer
    @Published var bufferRootPath: String { didSet { d.set(bufferRootPath, forKey: "bufferRootPath") } }
    @Published var bufferRetentionDays: Int { didSet { d.set(bufferRetentionDays, forKey: "bufferRetentionDays") } }
    @Published var clearBufferAtEndOfDay: Bool { didSet { d.set(clearBufferAtEndOfDay, forKey: "clearBufferAtEndOfDay") } }
    @Published var scanQRInImages: Bool { didSet { d.set(scanQRInImages, forKey: "scanQRInImages") } }
    /// Secure Mode: copies stay on the clipboard but aren't saved to the buffer.
    /// Kept across launches — a restart mid-way shouldn't start saving again.
    @Published var secureMode: Bool { didSet { d.set(secureMode, forKey: "secureMode") } }
    /// Ports (dev servers on localhost) is on — off, it isn't checked at all.
    @Published var showPorts: Bool { didSet { d.set(showPorts, forKey: "showPorts") } }
    /// The Tools page: its tiles' order, and the ones not shown there (a hidden
    /// tool still works by its shortcut).
    @Published var toolItemOrder: [String] { didSet { d.set(toolItemOrder, forKey: "toolItemOrder") } }
    @Published var hiddenToolItems: [String] { didSet { d.set(hiddenToolItems, forKey: "hiddenToolItems") } }
    /// One-shot tools switched off: no tile, no shortcut, never run.
    @Published var disabledTools: [String] { didSet { d.set(disabledTools, forKey: "disabledTools") } }

    // MARK: Notch
    @Published var recallMinutes: Int { didSet { d.set(recallMinutes, forKey: "recallMinutes") } }
    @Published var defaultModuleRaw: String { didSet { d.set(defaultModuleRaw, forKey: "defaultModuleRaw") } }
    @Published var openMediaOnHover: Bool { didSet { d.set(openMediaOnHover, forKey: "openMediaOnHover") } }
    /// What the music island shows while playing: the equalizer or the cover.
    @Published var musicIslandCover: Bool { didSet { d.set(musicIslandCover, forKey: "musicIslandCover") } }
    /// A click on the music island plays / pauses (else it opens the Media tab).
    @Published var mediaIslandClickToggles: Bool {
        didSet { d.set(mediaIslandClickToggles, forKey: "mediaIslandClickToggles") }
    }
    /// A new track's name drops down under the brow for a few seconds.
    @Published var showTrackChange: Bool { didSet { d.set(showTrackChange, forKey: "showTrackChange") } }
    @Published var showCharging: Bool { didSet { d.set(showCharging, forKey: "showCharging") } }

    // MARK: Tools — global shortcut per tool (Tool.rawValue → combo)
    @Published var toolShortcuts: [String: Shortcut] {
        didSet { d.set(try? JSONEncoder().encode(toolShortcuts), forKey: "toolShortcuts") }
    }
    @Published var reverseMouseScroll: Bool { didSet { d.set(reverseMouseScroll, forKey: "reverseMouseScroll") } }

    // MARK: Terminal (`cape done`)
    @Published var shellAuto: Bool { didSet { d.set(shellAuto, forKey: "shellAuto") } }
    @Published var shellAutoSeconds: Int { didSet { d.set(shellAutoSeconds, forKey: "shellAutoSeconds") } }
    @Published var shellSound: Bool { didSet { d.set(shellSound, forKey: "shellSound") } }

    // MARK: Updates
    @Published var autoCheckUpdates: Bool { didSet { d.set(autoCheckUpdates, forKey: "autoCheckUpdates") } }

    // MARK: Tasks
    @Published var reminderSound: Bool { didSet { d.set(reminderSound, forKey: "reminderSound") } }
    @Published var reminderSoundName: String { didSet { d.set(reminderSoundName, forKey: "reminderSoundName") } }
    /// ⏰ on the reminder strip: ring again in this many minutes.
    @Published var reminderSnoozeMinutes: Int { didSet { d.set(reminderSnoozeMinutes, forKey: "reminderSnoozeMinutes") } }
    /// An unanswered reminder slides away after a while and comes back (with the
    /// sound) every `reminderRepeatMinutes` — else it stays until answered.
    @Published var reminderRepeat: Bool { didSet { d.set(reminderRepeat, forKey: "reminderRepeat") } }
    @Published var reminderRepeatMinutes: Int { didSet { d.set(reminderRepeatMinutes, forKey: "reminderRepeatMinutes") } }

    // MARK: Modules (order + which are enabled)
    @Published var moduleOrder: [String] { didSet { d.set(moduleOrder, forKey: "moduleOrder") } }
    @Published var disabledModules: [String] { didSet { d.set(disabledModules, forKey: "disabledModules") } }

    // MARK: Timer
    @Published var shortBreakMinutes: Int { didSet { d.set(shortBreakMinutes, forKey: "shortBreakMinutes") } }
    @Published var longBreakMinutes: Int { didSet { d.set(longBreakMinutes, forKey: "longBreakMinutes") } }
    @Published var pomodoroSound: Bool { didSet { d.set(pomodoroSound, forKey: "pomodoroSound") } }

    // MARK: Voice
    @Published var voiceModel: String { didSet { d.set(voiceModel, forKey: "voiceModel") } }
    @Published var voiceLanguage: String { didSet { d.set(voiceLanguage, forKey: "voiceLanguage") } }
    @Published var voiceTranslate: Bool { didSet { d.set(voiceTranslate, forKey: "voiceTranslate") } }
    @Published var voiceHotkey: Bool { didSet { d.set(voiceHotkey, forKey: "voiceHotkey") } }
    @Published var voiceHotkeyTrigger: String { didSet { d.set(voiceHotkeyTrigger, forKey: "voiceHotkeyTrigger") } }
    @Published var voiceHoldFn: Bool { didSet { d.set(voiceHoldFn, forKey: "voiceHoldFn") } }
    @Published var voiceHoldRightOption: Bool { didSet { d.set(voiceHoldRightOption, forKey: "voiceHoldRightOption") } }
    @Published var voicePreload: Bool { didSet { d.set(voicePreload, forKey: "voicePreload") } }
    @Published var pomodoroSoundName: String { didSet { d.set(pomodoroSoundName, forKey: "pomodoroSoundName") } }
    @Published var soundDuringDND: Bool { didSet { d.set(soundDuringDND, forKey: "soundDuringDND") } }

    // MARK: Screen Time
    @Published var screenTimeRetentionDays: Int { didSet { d.set(screenTimeRetentionDays, forKey: "screenTimeRetentionDays") } }
    @Published var screenTimeAppCount: Int { didSet { d.set(screenTimeAppCount, forKey: "screenTimeAppCount") } }
    /// Battery use counts only time off the charger (else: all the time).
    @Published var energyOnBatteryOnly: Bool { didSet { d.set(energyOnBatteryOnly, forKey: "energyOnBatteryOnly") } }
    /// Screen Time lists by battery use instead of time.
    @Published var screenTimeByEnergy: Bool { didSet { d.set(screenTimeByEnergy, forKey: "screenTimeByEnergy") } }

    // MARK: General
    @Published var launchAtLogin: Bool { didSet { applyLoginItem() } }
    /// Interface language (`AppLanguage`); applied at the next launch.
    @Published var appLanguage: String { didSet { d.set(appLanguage, forKey: AppLanguage.key) } }
    /// The app's icon (Settings › General): Monet (default), classic or another.
    @Published var appIcon: String { didSet { d.set(appIcon, forKey: AppIconChoice.key) } }
    @Published var trackClaude: Bool { didSet { d.set(trackClaude, forKey: "trackClaude") } }

    // MARK: Claude
    @Published var claudeSound: Bool { didSet { d.set(claudeSound, forKey: "claudeSound") } }
    @Published var claudeSoundName: String { didSet { d.set(claudeSoundName, forKey: "claudeSoundName") } }
    @Published var claudeSoundDuringDND: Bool { didSet { d.set(claudeSoundDuringDND, forKey: "claudeSoundDuringDND") } }
    @Published var claudeSoundMuteWhenFront: Bool { didSet { d.set(claudeSoundMuteWhenFront, forKey: "claudeSoundMuteWhenFront") } }
    @Published var claudeApprovals: Bool { didSet { d.set(claudeApprovals, forKey: "claudeApprovals") } }
    @Published var claudeApprovalTimeout: Int { didSet { d.set(claudeApprovalTimeout, forKey: "claudeApprovalTimeout") } }
    /// Clawd sits in the Claude island when a session finished while you were away.
    @Published var claudeMascot: Bool { didSet { d.set(claudeMascot, forKey: "claudeMascot") } }
    /// How long Clawd waits for you to look before leaving, in minutes.
    @Published var claudeMascotMinutes: Int { didSet { d.set(claudeMascotMinutes, forKey: "claudeMascotMinutes") } }
    /// Clawd dozes off when a finished session has waited this long, in minutes.
    @Published var claudeMascotSleepMinutes: Int { didSet { d.set(claudeMascotSleepMinutes, forKey: "claudeMascotSleepMinutes") } }
    /// Clawd waits for every finished session: with several in one app,
    /// switching to it (or opening one from the list) doesn't count for the rest.
    @Published var clawdPerSession: Bool { didSet { d.set(clawdPerSession, forKey: "clawdPerSession") } }

    private let d = UserDefaults.standard

    init() {
        bufferRootPath = d.string(forKey: "bufferRootPath")
            ?? AppModules.supportDirectory.appendingPathComponent("localBuffer").path
        bufferRetentionDays = d.object(forKey: "bufferRetentionDays") as? Int ?? 7
        clearBufferAtEndOfDay = d.object(forKey: "clearBufferAtEndOfDay") as? Bool ?? false
        scanQRInImages = d.object(forKey: "scanQRInImages") as? Bool ?? true
        secureMode = d.object(forKey: "secureMode") as? Bool ?? false
        showPorts = d.object(forKey: "showPorts") as? Bool ?? true
        // Keep known items, append new ones (like the tabs).
        var tools = (d.stringArray(forKey: "toolItemOrder") ?? []).filter { ToolItem(rawValue: $0) != nil }
        for t in ToolItem.allCases where !tools.contains(t.rawValue) { tools.append(t.rawValue) }
        toolItemOrder = tools
        hiddenToolItems = d.stringArray(forKey: "hiddenToolItems") ?? []
        // Get my IP talks to an outside service: off until someone turns it on.
        disabledTools = d.stringArray(forKey: "disabledTools") ?? [ToolItem.myIP.rawValue]
        recallMinutes = d.object(forKey: "recallMinutes") as? Int ?? 30
        defaultModuleRaw = d.string(forKey: "defaultModuleRaw") ?? Module.tasks.rawValue
        openMediaOnHover = d.object(forKey: "openMediaOnHover") as? Bool ?? false
        musicIslandCover = d.object(forKey: "musicIslandCover") as? Bool ?? false
        mediaIslandClickToggles = d.object(forKey: "mediaIslandClickToggles") as? Bool ?? true
        showTrackChange = d.object(forKey: "showTrackChange") as? Bool ?? true
        showCharging = d.object(forKey: "showCharging") as? Bool ?? true
        toolShortcuts = d.data(forKey: "toolShortcuts")
            .flatMap { try? JSONDecoder().decode([String: Shortcut].self, from: $0) } ?? [:]
        reverseMouseScroll = d.object(forKey: "reverseMouseScroll") as? Bool ?? false
        shellAuto = d.object(forKey: "shellAuto") as? Bool ?? false
        shellAutoSeconds = d.object(forKey: "shellAutoSeconds") as? Int ?? 30
        shellSound = d.object(forKey: "shellSound") as? Bool ?? true
        autoCheckUpdates = d.object(forKey: "autoCheckUpdates") as? Bool ?? true
        reminderSound = d.object(forKey: "reminderSound") as? Bool ?? true
        reminderSoundName = d.string(forKey: "reminderSoundName") ?? "Ping"
        reminderSnoozeMinutes = d.object(forKey: "reminderSnoozeMinutes") as? Int ?? 5
        reminderRepeat = d.object(forKey: "reminderRepeat") as? Bool ?? false
        reminderRepeatMinutes = d.object(forKey: "reminderRepeatMinutes") as? Int ?? 5

        // Normalize module order: keep known modules, append any new ones.
        var order = d.stringArray(forKey: "moduleOrder") ?? Module.allCases.map(\.rawValue)
        order = order.filter { Module(rawValue: $0) != nil }
        for m in Module.allCases where !order.contains(m.rawValue) { order.append(m.rawValue) }
        moduleOrder = order
        disabledModules = d.stringArray(forKey: "disabledModules") ?? []

        shortBreakMinutes = d.object(forKey: "shortBreakMinutes") as? Int ?? 5
        longBreakMinutes = d.object(forKey: "longBreakMinutes") as? Int ?? 15
        pomodoroSound = d.object(forKey: "pomodoroSound") as? Bool ?? true
        voiceModel = d.string(forKey: "voiceModel") ?? VoiceModels.defaultModel
        voiceLanguage = d.string(forKey: "voiceLanguage") ?? VoiceModels.defaultLanguage
        voiceTranslate = d.object(forKey: "voiceTranslate") as? Bool ?? false
        voiceHotkey = d.object(forKey: "voiceHotkey") as? Bool ?? false
        voiceHotkeyTrigger = d.string(forKey: "voiceHotkeyTrigger") ?? VoiceHotkeyTrigger.option.rawValue
        voiceHoldFn = d.object(forKey: "voiceHoldFn") as? Bool ?? false
        voiceHoldRightOption = d.object(forKey: "voiceHoldRightOption") as? Bool ?? false
        voicePreload = d.object(forKey: "voicePreload") as? Bool ?? true
        pomodoroSoundName = d.string(forKey: "pomodoroSoundName") ?? "Funk"
        soundDuringDND = d.object(forKey: "soundDuringDND") as? Bool ?? true

        screenTimeRetentionDays = d.object(forKey: "screenTimeRetentionDays") as? Int ?? 365
        screenTimeAppCount = d.object(forKey: "screenTimeAppCount") as? Int ?? 8
        energyOnBatteryOnly = d.object(forKey: "energyOnBatteryOnly") as? Bool ?? true
        screenTimeByEnergy = d.object(forKey: "screenTimeByEnergy") as? Bool ?? false

        appLanguage = AppLanguage.saved.rawValue
        appIcon = d.string(forKey: AppIconChoice.key) ?? AppIconChoice.monet.rawValue
        trackClaude = d.object(forKey: "trackClaude") as? Bool ?? false
        claudeSound = d.object(forKey: "claudeSound") as? Bool ?? false
        claudeSoundName = d.string(forKey: "claudeSoundName") ?? "Glass"
        claudeSoundDuringDND = d.object(forKey: "claudeSoundDuringDND") as? Bool ?? true
        claudeSoundMuteWhenFront = d.object(forKey: "claudeSoundMuteWhenFront") as? Bool ?? true
        claudeApprovals = d.object(forKey: "claudeApprovals") as? Bool ?? true
        claudeApprovalTimeout = d.object(forKey: "claudeApprovalTimeout") as? Int ?? 60
        claudeMascot = d.object(forKey: "claudeMascot") as? Bool ?? true
        claudeMascotMinutes = d.object(forKey: "claudeMascotMinutes") as? Int ?? 60
        claudeMascotSleepMinutes = d.object(forKey: "claudeMascotSleepMinutes") as? Int ?? 5
        clawdPerSession = d.object(forKey: "clawdPerSession") as? Bool ?? true
        launchAtLogin = (SMAppService.mainApp.status == .enabled)
    }

    // MARK: - Derived

    var bufferRoot: URL { URL(fileURLWithPath: bufferRootPath) }

    var orderedModules: [Module] { moduleOrder.compactMap { Module(rawValue: $0) } }
    func isEnabled(_ m: Module) -> Bool { !disabledModules.contains(m.rawValue) }
    var enabledModules: [Module] { orderedModules.filter(isEnabled) }

    var defaultModule: Module {
        let m = Module(rawValue: defaultModuleRaw) ?? .tasks
        return isEnabled(m) ? m : (enabledModules.first ?? .tasks)
    }

    // MARK: - Tools page

    var orderedToolItems: [ToolItem] { toolItemOrder.compactMap { ToolItem(rawValue: $0) } }
    var shownToolItems: [ToolItem] { orderedToolItems.filter(isShown) }

    /// Settings › Tools › On the Tools page: whether its tile is shown.
    func isVisible(_ item: ToolItem) -> Bool { !hiddenToolItems.contains(item.rawValue) }
    func setVisible(_ item: ToolItem, _ on: Bool) {
        hiddenToolItems.removeAll { $0 == item.rawValue }
        if !on { hiddenToolItems.append(item.rawValue) }
    }

    /// Settings › Tools › Tools: whether it works at all. The two switches are
    /// their own settings (the wheel, QR scanning); Ports is `showPorts`.
    func isEnabled(_ item: ToolItem) -> Bool {
        switch item {
        case .ports: return showPorts
        case .reverseWheel: return reverseMouseScroll
        case .qrInImages: return scanQRInImages
        default: return !disabledTools.contains(item.rawValue)
        }
    }
    func setEnabled(_ item: ToolItem, _ on: Bool) {
        switch item {
        case .ports: showPorts = on
        case .reverseWheel: reverseMouseScroll = on
        case .qrInImages: scanQRInImages = on
        default:
            disabledTools.removeAll { $0 == item.rawValue }
            if !on { disabledTools.append(item.rawValue) }
        }
    }
    func isToolOn(_ tool: Tool) -> Bool { ToolItem(rawValue: tool.rawValue).map(isEnabled) ?? true }

    /// A tile on the Tools page: shown, and — for a tool or Ports — switched on.
    /// A switch's tile stays while it's off (it's how you turn it back on).
    func isShown(_ item: ToolItem) -> Bool {
        guard isVisible(item) else { return false }
        switch item {
        case .reverseWheel, .qrInImages: return true
        default: return isEnabled(item)
        }
    }
    /// The shown tiles were rearranged in the notch: put them in that order,
    /// leaving hidden ones where they were.
    func reorderShownTools(_ shown: [ToolItem]) {
        var next = shown.makeIterator()
        toolItemOrder = orderedToolItems.map { isShown($0) ? (next.next() ?? $0) : $0 }.map(\.rawValue)
    }

    // MARK: - Module editing

    func moveModule(_ m: Module, up: Bool) {
        guard let i = moduleOrder.firstIndex(of: m.rawValue) else { return }
        let j = up ? i - 1 : i + 1
        guard moduleOrder.indices.contains(j) else { return }
        moduleOrder.swapAt(i, j)
    }

    func setModuleEnabled(_ m: Module, _ on: Bool) {
        if on {
            disabledModules.removeAll { $0 == m.rawValue }
        } else if !disabledModules.contains(m.rawValue) {
            // Never allow disabling the very last enabled module.
            guard enabledModules.count > 1 else { return }
            disabledModules.append(m.rawValue)
        }
    }

    // MARK: - Login item

    private func applyLoginItem() {
        do {
            if launchAtLogin {
                if SMAppService.mainApp.status != .enabled { try SMAppService.mainApp.register() }
            } else {
                if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            }
        } catch {
            // Ignore (e.g. running via `swift run` without a bundle).
        }
    }
}
