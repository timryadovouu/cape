import SwiftUI

enum Module: String, CaseIterable, Identifiable {
    case media, timer, tasks, buffer, screenTime
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .media: return "music.note"
        case .timer: return "timer"
        case .tasks: return "checklist"
        case .buffer: return "doc.on.clipboard"
        case .screenTime: return "hourglass"
        }
    }

    var name: String {
        switch self {
        case .media: return String(localized: "Media")
        case .timer: return String(localized: "Timer")
        case .tasks: return String(localized: "Tasks")
        case .buffer: return String(localized: "Buffer")
        case .screenTime: return String(localized: "Screen Time")
        }
    }
}

/// Contents of the expanded brow: live system metrics flanking the camera, an
/// icon rail, and the active module.
struct ExpandedPanel: View {
    @ObservedObject var state: NotchState
    @ObservedObject var settings: Settings
    @ObservedObject var system: SystemStats
    @ObservedObject var updater: Updater
    let modules: AppModules
    let notchWidth: CGFloat
    let topInset: CGFloat

    /// During the tour, a tab is highlighted only on its own step (not on the
    /// welcome / islands / setup pages).
    private var tourShowsTab: Bool {
        guard let index = state.tourStep else { return true }
        let steps = Tour.steps(settings)
        guard steps.indices.contains(index), case .module = steps[index] else { return false }
        return true
    }

    private var current: Module {
        settings.isEnabled(state.currentModule)
            ? state.currentModule
            : (settings.enabledModules.first ?? .tasks)
    }

    var body: some View {
        VStack(spacing: 8) {
            headerMetrics.frame(height: topInset)
            // The tour shows the real rail (not clickable) and the real tab, with
            // its explanation in a strip below; welcome / islands / setup have pages.
            rail.allowsHitTesting(state.tourStep == nil)
            if let index = state.tourStep {
                let steps = Tour.steps(settings)
                switch steps.indices.contains(index) ? steps[index] : .welcome {
                case .module, .tools: modulePanel
                case let step: TourPage(step: step, settings: settings, state: state, modules: modules)
                }
                TourCaption(state: state, settings: settings)
            } else {
                modulePanel
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 2)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .foregroundStyle(.white)
    }

    private var modulePanel: some View {
            Group {
                if state.showingTools {
                    ToolsPanel(settings: settings, state: state, modules: modules)
                } else {
                    switch current {
                    case .media: MediaPanel(media: modules.media)
                    case .timer: PomodoroPanel(model: modules.pomodoro, claude: modules.claude)
                    case .tasks: TodoPanel(store: modules.todo, state: state)
                    case .buffer: BufferPanel(manager: modules.buffer, state: state, voice: modules.voice,
                                              settings: modules.settings)
                    case .screenTime: ScreenTimePanel(usage: modules.usage, energy: modules.energy, state: state, settings: settings)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - System metrics (in the black areas beside the camera)

    private var headerMetrics: some View {
        HStack(spacing: 0) {
            metric("CPU", system.cpu, "\(Int(system.cpu * 100))%", .capeRed)
                .frame(maxWidth: .infinity)

            Color.clear.frame(width: notchWidth)   // camera gap

            metric("RAM", system.ramFraction, ramValue,
                   Color(red: 0.4, green: 0.75, blue: 1.0))
                .frame(maxWidth: .infinity)
        }
    }

    private var ramValue: String {
        let gb = 1_073_741_824.0
        return String(format: "%.1f/%d GB", system.ramUsed / gb, Int((system.ramTotal / gb).rounded()))
    }

    private func metric(_ label: String, _ fraction: Double, _ value: String, _ color: Color) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .frame(width: 30, alignment: .leading)
            Capsule().fill(Color.white.opacity(0.14))
                .frame(width: 54, height: 7)
                .overlay(alignment: .leading) {
                    Capsule().fill(color)
                        .frame(width: 54 * min(1, max(0.03, fraction)), height: 7)
                }
            Text(value)
                .font(.system(size: 10, weight: .semibold)).monospacedDigit()
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize()
        }
    }

    // MARK: - Rail

    private var rail: some View {
        HStack(spacing: 5) {
            ForEach(settings.enabledModules) { module in
                tab(module)
            }
            // Tabs on the left; actions (tools, settings, quit) on the right.
            Rectangle().fill(Color.white.opacity(0.12)).frame(width: 1, height: 20)
            toolsButton
            iconButton("gearshape.fill",
                       tint: .coral,
                       help: String(localized: "Settings")) {
                modules.settingsWindow.toggle()
            }
            .overlay(alignment: .topTrailing) {
                // An update is waiting — a dot on the gear, like an app badge.
                if updater.availableRelease != nil {
                    Circle().fill(Color.coral)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().strokeBorder(Color.black, lineWidth: 1.5))
                        .offset(x: 2, y: -2)
                        .help("Update available — see Settings")
                }
            }
            HoldToQuitButton()
        }
    }

    /// Opens the Tools page (pick color, clean keyboard, …) — styled like a tab.
    private var toolsButton: some View {
        let active = state.showingTools
        return Button { state.showingTools.toggle() } label: {
            Image(systemName: "square.grid.2x2.fill")
                .font(.system(size: 13, weight: active ? .bold : .medium))
                .frame(width: 40, height: 32)
                .foregroundStyle(active ? .white : .white.opacity(0.5))
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(active ? Color.white.opacity(0.24) : Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Color.white.opacity(active ? 0.35 : 0), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help("Tools")
    }

    private func tab(_ module: Module) -> some View {
        let active = current == module && !state.showingTools && tourShowsTab
        return Button { state.selectModule(module) } label: {
            Image(systemName: module.icon)
                .font(.system(size: 13, weight: active ? .bold : .medium))
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .foregroundStyle(active ? .white : .white.opacity(0.5))
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(active ? Color.white.opacity(0.24) : Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Color.white.opacity(active ? 0.35 : 0), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help(module.name)
    }

    private func iconButton(_ icon: String, tint: Color, help: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .frame(width: 40, height: 32)
                .foregroundStyle(tint)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(tint.opacity(0.14))
                )
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

/// ⏻ in the rail, styled like the gear: hold it and a red ring closes around
/// the symbol; once it's full, Cape quits. Let go early and nothing happens —
/// no quitting by a stray click.
private struct HoldToQuitButton: View {
    @State private var progress: CGFloat = 0
    private static let hold: Double = 0.8

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.capeRed, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 22, height: 22)
            Image(systemName: "power")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.capeRed)
        }
        .frame(width: 40, height: 32)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.capeRed.opacity(progress > 0 ? 0.24 : 0.14))
        )
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: Self.hold, maximumDistance: 30) {
            NSApp.terminate(nil)
        } onPressingChanged: { pressing in
            withAnimation(pressing ? .linear(duration: Self.hold) : .easeOut(duration: 0.2)) {
                progress = pressing ? 1 : 0
            }
        }
        .help(String(localized: "Hold to quit Cape"))
    }
}
