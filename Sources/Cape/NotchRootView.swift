import SwiftUI

/// Root view: the "brow" that lives over the physical notch and expands on
/// hover, Dynamic-Island style.
struct NotchRootView: View {
    @ObservedObject var state: NotchState
    @ObservedObject var pomodoro: PomodoroModel
    @ObservedObject var media: MediaController
    @ObservedObject var claude: ClaudeSessionsManager
    @ObservedObject var settings: Settings
    @ObservedObject var todo: TodoStore
    let modules: AppModules
    let metrics: NotchMetrics

    @State private var playFlash = false   // brief play glyph when playback resumes

    // Expanded panel size.
    static let panelWidth: CGFloat = 560
    static let panelHeight: CGFloat = 272
    static let panelHeightTall: CGFloat = 430
    static func expandedHeight(_ tall: Bool) -> CGFloat { tall ? panelHeightTall : panelHeight }

    static let timerPillWidth: CGFloat = 70
    static let pomodoroControlsWidth: CGFloat = 94   // inline pause / next / cancel strip
    /// One width for the small side islands — music (left), the copy flash
    /// (left) and Claude (right) — so the brow grows by the same amount on each side.
    static let islandWidth: CGFloat = 40
    static let mediaIslandWidth = islandWidth        // equalizer / pause glyph, left of the camera
    static let claudeIslandWidth = islandWidth       // Claude's dot, right of the camera

    /// The Claude island's width: one or two Clawds fit the usual island; more
    /// stand side by side in a wider one.
    static func claudeIslandWidth(clawds: Int) -> CGFloat {
        clawds <= 2 ? islandWidth : CGFloat(clawds) * 18 + CGFloat(clawds - 1) * 2 + 8
    }
    private let timerPillW = NotchRootView.timerPillWidth
    private let buttonsW = NotchRootView.pomodoroControlsWidth
    private let eqW = NotchRootView.mediaIslandWidth
    /// The pulsing dot sits centered; Clawds may need more room.
    private var claudeW: CGFloat {
        showClawds ? Self.claudeIslandWidth(clawds: claude.clawds.count) : Self.claudeIslandWidth
    }
    // The window is shifted up by this much (see NotchController); the island is
    // grown upward by the same amount so black covers the very top rows with no
    // thin gap, while everything below stays put.
    static let topOvershoot: CGFloat = 3

    private var notchW: CGFloat { metrics.notchWidth }
    private var notchH: CGFloat { metrics.notchHeight }
    /// A pomodoro session exists (running or paused) — the collapsed pill stays up.
    private var timerActive: Bool { !state.expanded && pomodoro.isActive }
    private var playing: Bool { media.isPlaying && settings.isEnabled(.media) }
    /// A track is loaded but paused.
    private var paused: Bool {
        !state.expanded && media.source != .none && !media.isPlaying && settings.isEnabled(.media)
    }

    private var rightExt: CGFloat {
        guard timerActive else { return 0 }
        return timerPillW + (state.pomodoroControls ? buttonsW : 0)
    }

    /// Claude island: coral while ≥1 session is working, amber when one waits for
    /// you, Clawd when one finished while you were away.
    private var showClaude: Bool {
        !state.expanded && settings.trackClaude && (claude.anyWorking || claude.needsYou || !claude.clawds.isEmpty)
    }
    private var showBlob: Bool { settings.trackClaude && (claude.anyWorking || claude.needsYou) }
    private var showClawds: Bool { !showBlob && settings.trackClaude && !claude.clawds.isEmpty }
    /// With a strip down (dictation, `cape done`, a reminder) and no Claude island,
    /// an empty one keeps the brow symmetric around the camera.
    private var claudeExt: CGFloat {
        showClaude ? claudeW
            : (showNotice || showSecure || showIP || showDone || showTrack || showReminder ? Self.islandWidth : 0)
    }

    /// The sessions list dropped down from the Claude island (on hover).
    private var showPeek: Bool { showClaude && state.claudePeek && !claude.sessions.isEmpty }
    /// The dictation strip ("needs a model" → download → ready) — under the brow,
    /// unless the Claude list is open.
    private var showNotice: Bool { !state.expanded && state.voiceNotice && !showPeek }
    /// Secure Mode switched on / off, or a copy it didn't save — you just did that.
    private var showSecure: Bool {
        !state.expanded && state.secureNote != nil && !showPeek && !showNotice
    }
    /// Get my IP, asked by its shortcut — before `cape done`: you just asked.
    private var showIP: Bool {
        !state.expanded && state.myIPInStrip && state.myIP != nil && !showPeek && !showNotice && !showSecure
    }
    /// A terminal command finished — after the ones above, which it waits behind.
    private var showDone: Bool {
        !state.expanded && state.shellDone != nil && !showPeek && !showNotice && !showSecure && !showIP
    }
    /// A new track started (Settings › Media) — after the ones above.
    private var showTrack: Bool {
        !state.expanded && state.trackStrip && settings.isEnabled(.media)
            && !showPeek && !showNotice && !showSecure && !showIP && !showDone
    }
    /// A task came due — it stays until answered, so the brief ones above go over
    /// it for their few seconds and it comes back.
    private var showReminder: Bool {
        !state.expanded && !todo.ringing.isEmpty && !state.reminderHidden
            && !showPeek && !showNotice && !showSecure && !showDone && !showTrack
    }
    /// Whatever hangs below the brow, and how tall it is.
    private var showDrop: Bool { showPeek || showNotice || showSecure || showIP || showDone || showTrack || showReminder }
    private var dropH: CGFloat {
        showPeek ? peekContentH
            : showNotice ? VoiceNoticePanel.height
            : showSecure ? SecureStrip.height
            : showIP ? IPStrip.height
            : showDone ? ShellDoneStrip.height
            : showTrack ? TrackStrip.height
            : showReminder ? ReminderStrip.height : 0
    }
    private var peekContentH: CGFloat {
        ClaudePeekPanel.height(sessions: claude.sessions, permissions: claude.permissions)
    }
    /// From the brow's left end (the left island, or the camera cutout) to the
    /// Claude island's right edge — never wider; long names get an ellipsis.
    private var peekW: CGFloat { leftExt + notchW + claudeExt }
    /// Horizontal center of the peek, relative to the camera.
    private var peekShift: CGFloat { notchW / 2 + claudeExt - peekW / 2 }

    /// Left extension shows either a transient alert or a music equalizer.
    private var leftExt: CGFloat {
        guard !state.expanded else { return 0 }
        if let alert = state.alert { return Self.alertWidth(alert) }
        if playing || paused { return eqW }   // same width so ⏯ doesn't shift the notch
        // With the Claude list open and nothing on the left, an empty island
        // mirrors Claude's so the brow and the list stay centered on the camera.
        if showDrop { return Self.islandWidth }
        return 0
    }

    /// Width of a left-side alert: the charging badge, an icon-only flash (one
    /// island wide, like the music one), or icon + text.
    static func alertWidth(_ alert: NotchAlert) -> CGFloat {
        if alert.battery != nil { return 96 }
        return alert.text == nil ? islandWidth : 50 + CGFloat(alert.text?.count ?? 0) * 7.5
    }

    private var islandW: CGFloat {
        // Collapsed, a side with no island ends exactly at the cutout's edge (the
        // window is centered on the physical notch — see NotchMetrics.centerX).
        state.expanded ? Self.panelWidth : notchW + leftExt + claudeExt + rightExt
    }
    private var islandH: CGFloat { (state.expanded ? Self.expandedHeight(state.tall) : notchH) + Self.topOvershoot }
    private var radius: CGFloat { state.expanded ? 28 : min(13, notchH / 2) }
    // Shift the center so the middle (notch) portion stays over the camera.
    private var centerShift: CGFloat { state.expanded ? 0 : (claudeExt + rightExt - leftExt) / 2 }

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear
            // The black shape — the only thing that morphs between brow and panel.
            // With a side island (music, timer, Claude…) the brow sits off-center,
            // so the shape also travels sideways to the centered panel.
            UnevenRoundedRectangle(cornerRadii: .init(bottomLeading: radius, bottomTrailing: radius),
                                   style: .continuous)
                .fill(Color.black)
                .overlay(
                    UnevenRoundedRectangle(cornerRadii: .init(bottomLeading: radius, bottomTrailing: radius),
                                           style: .continuous)
                        .strokeBorder(Color.white.opacity(state.expanded ? 0.09 : 0), lineWidth: 1)
                )
                .shadow(color: .black.opacity(state.expanded ? 0.55 : 0), radius: 16, y: 8)
                .frame(width: islandW, height: islandH)
                .offset(x: centerShift)
            // The Claude sessions list — or the dictation / `cape done` / reminder strip — grows
            // down out of the brow (hidden under it otherwise).
            UnevenRoundedRectangle(cornerRadii: .init(bottomLeading: showDrop ? 18 : radius,
                                                      bottomTrailing: showDrop ? 18 : radius),
                                   style: .continuous)
                .fill(Color.black)
                .shadow(color: .black.opacity(showDrop ? 0.5 : 0), radius: 12, y: 6)
                .frame(width: peekW, height: islandH + dropH)
                .offset(x: peekShift)
                .opacity(state.expanded ? 0 : 1)
            if showPeek {
                ClaudePeekPanel(claude: claude)
                    .frame(width: peekW, height: peekContentH)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showNotice {
                VoiceNoticePanel(voice: modules.voice, state: state, closeInStrip: showClaude)
                    .frame(width: peekW, height: VoiceNoticePanel.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showSecure, let note = state.secureNote {
                SecureStrip(note: note) { state.toggleSecureMode?() }
                    .frame(width: peekW, height: SecureStrip.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showIP, let info = state.myIP {
                IPStrip(info: info) { state.copyMyIP() }
                    .frame(width: peekW, height: IPStrip.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showDone, let done = state.shellDone {
                ShellDoneStrip(done: done) { state.openShellDone() }
                    .frame(width: peekW, height: ShellDoneStrip.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showTrack {
                TrackStrip(media: media) { state.openMediaTab?() }
                    .frame(width: peekW, height: TrackStrip.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            } else if showReminder {
                ReminderStrip(ringing: todo.ringing, hovered: state.reminderHover,
                              snoozeMinutes: settings.reminderSnoozeMinutes,
                              onDone: { if let t = todo.ringing.first { todo.toggle(t) } },
                              onSnooze: {
                                  guard let t = todo.ringing.first else { return }
                                  todo.setDue(t, Date().addingTimeInterval(TimeInterval(settings.reminderSnoozeMinutes * 60)))
                              },
                              onDismiss: { todo.dismissRinging() })
                    .frame(width: peekW, height: ReminderStrip.height)
                    .offset(x: peekShift, y: islandH)
                    .transition(Self.panelSwap)
            }
            // The content is a separate layer laid out in its *final* place, so it
            // never rides along with that sideways travel.
            content
        }
        .animation(.spring(response: 0.26, dampingFraction: 0.86), value: state.expanded)
        .animation(.spring(response: 0.28, dampingFraction: 0.72), value: state.alert)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: pomodoro.isActive)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: state.pomodoroControls)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: playing)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: paused)
        .animation(.spring(response: 0.3, dampingFraction: 0.78), value: showClaude)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: showPeek)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: showNotice)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: showDone)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: peekContentH)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: showReminder)
        .animation(.spring(response: 0.28, dampingFraction: 0.84), value: showIP)
        .animation(.spring(response: 0.34, dampingFraction: 0.84), value: state.tall)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        // Fill into the notch/menu-bar safe area so no thin gap shows at the top.
        .ignoresSafeArea(.all)
        .onChange(of: playing) { isPlaying in
            if isPlaying {
                playFlash = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { playFlash = false }
            }
        }
    }

    @ViewBuilder private var content: some View {
        if state.expanded {
            ExpandedPanel(state: state, settings: modules.settings, system: modules.system,
                          updater: modules.updater, modules: modules, notchWidth: notchW,
                          topInset: notchH + Self.topOvershoot)
                .frame(width: Self.panelWidth, height: islandH, alignment: .top)
                .clipShape(UnevenRoundedRectangle(cornerRadii: .init(bottomLeading: 28, bottomTrailing: 28),
                                                  style: .continuous))
                .transition(Self.panelSwap)
        } else {
            collapsed
                .frame(width: islandW, height: islandH, alignment: .top)
                .offset(x: centerShift)
                .transition(Self.browSwap)
        }
    }

    /// The panel fades in a beat late — once the shape has grown under it, so no
    /// text shows past its edge — and vanishes at once when closing.
    private static let panelSwap = AnyTransition.asymmetric(
        insertion: .opacity.animation(.easeOut(duration: 0.16).delay(0.1)),
        removal: .opacity.animation(.easeIn(duration: 0.06))
    )
    /// The brow's islands (⏸, timer, …) are back immediately on close.
    private static let browSwap = AnyTransition.asymmetric(
        insertion: .opacity.animation(.easeOut(duration: 0.12)),
        removal: .opacity.animation(.easeIn(duration: 0.06))
    )

    private var collapsed: some View {
        HStack(spacing: 0) {
            // Left extension — alert, or music equalizer while playing.
            ZStack {
                if let alert = state.alert, let level = alert.battery {
                    ChargingBadge(level: level)
                        .transition(.scale.combined(with: .opacity))
                } else if let alert = state.alert, let lock = alert.lock {
                    AnimatedLock(locked: lock == .locking, animateOnAppear: true, scale: 1.05)
                        .id(lock)
                        .transition(.scale.combined(with: .opacity))
                } else if let alert = state.alert {
                    HStack(spacing: 5) {
                        Image(systemName: alert.icon)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(alert.color)
                        if let text = alert.text {
                            Text(text)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .fixedSize()
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                } else if playing {
                    if playFlash {
                        Image(systemName: "play.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.coral)
                    } else if settings.musicIslandCover, let art = media.artwork {
                        // The album cover instead of the equalizer (Settings › Media).
                        Image(nsImage: art)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 22, height: 22)
                            .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            // Centered on the black island as you see it (it runs up past
                            // the screen's edge), not just on the part below the edge.
                            .offset(y: -2)
                            .transition(.opacity)
                    } else {
                        EqualizerBars(color: Color(red: 0.35, green: 0.85, blue: 0.45))
                            .transition(.opacity)
                    }
                } else if paused {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.coral)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: leftExt)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            // Click the music island: ⏸ → play, equalizer → pause — or, with that
            // off in Settings › Media, open the Media tab.
            .onTapGesture {
                guard state.alert == nil, playing || paused else { return }
                state.mediaIslandClicked = true
                if settings.mediaIslandClickToggles { media.playPause() } else { state.openMediaTab?() }
            }

            // Center — camera area, drawn empty.
            Color.clear.frame(width: notchW)

            // Claude island — inner to the timer: the blob while a session thinks
            // or waits for you, Clawd once one is done and you haven't looked.
            ZStack {
                if showClaude {
                    if showBlob {
                        ClaudeBlob(attention: claude.needsYou)
                            .frame(width: 11, height: 11)
                            .transition(.scale.combined(with: .opacity))
                    } else if showClawds {
                        HStack(spacing: 2) {
                            ForEach(claude.clawds) { slot in
                                Clawd(asleep: slot.asleep && !state.claudePeek,   // hovering wakes him
                                      look: state.clawdLook,
                                      stretching: pomodoro.isRunning && pomodoro.phase != .work,
                                      exit: slot.leaving)
                            }
                        }
                        .transition(.opacity)
                    }
                } else if showNotice {
                    // The island beside the dictation strip: its ✕.
                    VoiceNoticeClose(state: state, voice: modules.voice)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: claudeExt, height: notchH)
            .clipped()            // walking home, he goes behind the camera
            .contentShape(Rectangle())
            .onTapGesture {
                // Clawd: straight to the session that finished (the latest one).
                guard showClawds,
                      let done = claude.sessions.first(where: { $0.status == .done && !$0.seen }) else { return }
                state.claudePeek = false
                claude.focus(done)
            }

            // Right extension — countdown pill, plus inline controls on hover.
            ZStack {
                if pomodoro.isActive {
                    HStack(spacing: 6) {
                        pomodoroTime
                        if state.pomodoroControls {
                            pomodoroButtons
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    .transition(.opacity)
                }
            }
            .frame(width: rightExt)
        }
        .frame(height: notchH)
        .padding(.top, Self.topOvershoot)   // keep content below the extended black top
    }

    /// Collapsed countdown. Blinks gently while paused so it's clear the timer is
    /// on hold (not counting down).
    private var pomodoroTime: some View {
        Text(formatTime(pomodoro.timeRemaining))
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(phaseColor(pomodoro.phase))
            .modifier(Blink(active: !pomodoro.isRunning))
            .id(pomodoro.isRunning)            // restart the blink on pause
            .fixedSize()
        .contentShape(Rectangle())
        .onTapGesture { pomodoro.toggle() }   // click the time itself to pause / resume
    }

    private var pomodoroButtons: some View {
        HStack(spacing: 4) {
            pomoButton(pomodoro.isRunning ? "pause.fill" : "play.fill") { pomodoro.toggle() }
            pomoButton("forward.fill") { pomodoro.skip() }
            pomoButton("xmark") { pomodoro.cancel() }
        }
    }

    private func pomoButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .frame(width: 26, height: 20)
                .foregroundStyle(.white)
                .background(Color.white.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// The always-on animations below (equalizer, Claude blob, bell, paused timer)
// are SwiftUI repeating animations of scale / opacity / rotation, which the
// render loop plays by itself. (They used to be TimelineView(.animation), which
// re-ran the views — and re-laid out the whole notch window — every frame.)

/// Three pulsing bars, like the Dynamic Island "now playing" indicator. Each
/// bar bounces at its own pace, so together they don't look like a loop.
struct EqualizerBars: View {
    var color: Color

    var body: some View {
        HStack(spacing: 2.5) {
            Bar(color: color, low: 0.3, high: 1.0, period: 0.42, delay: 0)
            Bar(color: color, low: 0.25, high: 0.8, period: 0.55, delay: 0.12)
            Bar(color: color, low: 0.35, high: 0.95, period: 0.47, delay: 0.25)
        }
        .frame(height: 16)
    }

    private struct Bar: View {
        let color: Color
        let low: CGFloat, high: CGFloat
        let period: Double, delay: Double
        @State private var up = false

        var body: some View {
            Capsule()
                .fill(color)
                .frame(width: 3, height: 16)
                .scaleEffect(x: 1, y: up ? high : low)
                .onAppear {
                    withAnimation(.easeInOut(duration: period).repeatForever(autoreverses: true).delay(delay)) {
                        up = true
                    }
                }
        }
    }
}

/// A gentle 0.9 ↔ 0.45 opacity pulse while `active` (the paused timer).
private struct Blink: ViewModifier {
    let active: Bool
    @State private var dim = false

    func body(content: Content) -> some View {
        content
            .opacity(active ? (dim ? 0.45 : 0.9) : 1)
            .onAppear {
                guard active else { return }
                withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) { dim = true }
            }
    }
}

/// Charger-connected flash: the bolt springs in with a pulsing coral glow, a
/// mini battery fills up to the current level, then the percent fades in.
struct ChargingBadge: View {
    let level: Double   // 0…1

    @State private var boltIn = false
    @State private var glow = false
    @State private var fill = 0.0
    @State private var textIn = false

    private let bodyW: CGFloat = 22, bodyH: CGFloat = 11, inset: CGFloat = 1.5

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.coral)
                .shadow(color: Color.coral.opacity(glow ? 0.95 : 0.2), radius: glow ? 5 : 1)
                .scaleEffect(boltIn ? 1 : 0.2)
                .rotationEffect(.degrees(boltIn ? 0 : -25))

            HStack(spacing: 1) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(Color.coral)
                        .frame(width: max(0, (bodyW - inset * 2) * fill), height: bodyH - inset * 2)
                        .padding(.leading, inset)
                }
                .frame(width: bodyW, height: bodyH)
                Capsule().fill(Color.white.opacity(0.55)).frame(width: 1.5, height: 4)
            }

            Text("\(Int((level * 100).rounded()))%")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .fixedSize()
                .opacity(textIn ? 1 : 0)
                .offset(x: textIn ? 0 : -4)
        }
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.45)) { boltIn = true }
            withAnimation(.easeOut(duration: 0.9).delay(0.15)) { fill = level }
            withAnimation(.easeOut(duration: 0.3).delay(0.55)) { textIn = true }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true).delay(0.3)) { glow = true }
        }
    }
}

/// Coral bell that rings in short bursts (a quick wiggle every ~2.4 s) — the
/// glyph on the reminder strip under the brow.
struct RingingBell: View {
    @State private var angle = 0.0
    @State private var glow = false
    private let every = Timer.publish(every: 2.4, on: .main, in: .common).autoconnect()

    var body: some View {
        Image(systemName: "bell.fill")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color.coral)
            .rotationEffect(.degrees(angle), anchor: .top)
            .shadow(color: Color.coral.opacity(glow ? 0.6 : 0), radius: 4)
            .onAppear(perform: ring)
            .onReceive(every) { _ in ring() }
    }

    /// One burst: a quick wiggle with a glow, then back to rest.
    private func ring() {
        withAnimation(.easeOut(duration: 0.1)) { glow = true }
        withAnimation(.easeInOut(duration: 0.06).repeatCount(9, autoreverses: true)) { angle = 16 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            withAnimation(.easeOut(duration: 0.15)) { angle = 0; glow = false }
        }
    }
}

/// Small pulsing coral "blob" shown while a Claude session is thinking; amber
/// and blinking (no pulse) when a session waits for you.
struct ClaudeBlob: View {
    var attention = false
    static let amber = Color(red: 1.0, green: 0.74, blue: 0.24)

    var body: some View {
        // Separate views, so switching mode starts the other animation afresh.
        if attention { AmberBlink() } else { CoralPulse() }
    }

    private struct CoralPulse: View {
        @State private var up = false
        var body: some View {
            Circle()
                .fill(Color.coral)
                .scaleEffect(up ? 1 : 0.7)
                .opacity(up ? 1 : 0.6)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) { up = true }
                }
        }
    }

    private struct AmberBlink: View {
        @State private var on = true
        var body: some View {
            Circle()
                .fill(ClaudeBlob.amber)
                .opacity(on ? 1 : 0.35)
                .shadow(color: ClaudeBlob.amber.opacity(on ? 0.7 : 0), radius: 3)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { on = false }
                }
        }
    }
}
