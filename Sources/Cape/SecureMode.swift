import SwiftUI

// Secure Mode: while it's on, copies work as usual but the buffer doesn't keep
// them. Turned on and off by its shortcut (Settings › Tools) or the lock in the
// Buffer tab; it stays on across launches. No permanent mark on the brow — the
// first copy it lets go by says so instead (once per switching on, and once
// after a launch).

/// A padlock drawn in two pieces, so the shackle can move — like the lock of
/// Face ID on the iPhone. Locking, the shackle swings back over the body and
/// drops in with a snap; opening, it lifts and swings out around its right leg.
struct AnimatedLock: View {
    /// Where it ends up.
    let locked: Bool
    /// Play the move from the other state as it appears (the brow's flash);
    /// otherwise it starts where it is and moves when `locked` changes.
    let animateOnAppear: Bool
    /// Opaque, so the shackle's legs don't show through the body; fade the
    /// whole lock with `.opacity` instead.
    let color: Color
    /// 1 ≈ an 11-pt symbol: 12 × 14 pt, the open shackle reaching 4 pt further right.
    let scale: CGFloat

    @State private var lift: CGFloat
    @State private var swing: Double

    private static let openLift: CGFloat = 2

    init(locked: Bool, animateOnAppear: Bool = false, color: Color = .coral, scale: CGFloat = 1) {
        self.locked = locked
        self.animateOnAppear = animateOnAppear
        self.color = color
        self.scale = scale
        let startLocked = animateOnAppear ? !locked : locked
        _lift = State(initialValue: startLocked ? 0 : Self.openLift)
        _swing = State(initialValue: startLocked ? 0 : 180)
    }

    var body: some View {
        let u = scale
        ZStack(alignment: .topLeading) {
            // Its legs run down into the body (drawn over them) while it's shut.
            Shackle()
                .stroke(color, style: StrokeStyle(lineWidth: 1.8 * u, lineCap: .round))
                .frame(width: 6.4 * u, height: 7 * u)
                .rotation3DEffect(.degrees(swing), axis: (x: 0, y: 1, z: 0),
                                  anchor: .trailing, perspective: 0.2)
                .offset(x: 2.8 * u, y: (0.9 - lift) * u)
            RoundedRectangle(cornerRadius: 2.4 * u, style: .continuous)
                .fill(color)
                .frame(width: 11 * u, height: 8 * u)
                .offset(x: 0.5 * u, y: 6 * u)
        }
        .frame(width: 12 * u, height: 14 * u, alignment: .topLeading)
        .compositingGroup()
        .onAppear { if animateOnAppear { move(toLocked: locked, delay: 0.22) } }
        .onChange(of: locked) { move(toLocked: $0, delay: 0) }
    }

    private func move(toLocked locked: Bool, delay: Double) {
        if locked {
            withAnimation(.easeInOut(duration: 0.28).delay(delay)) { swing = 0 }
            // An underdamped spring: it overshoots into the body and settles — the snap.
            withAnimation(.spring(response: 0.22, dampingFraction: 0.45).delay(delay + 0.26)) { lift = 0 }
        } else {
            withAnimation(.spring(response: 0.22, dampingFraction: 0.6).delay(delay)) { lift = Self.openLift }
            withAnimation(.easeInOut(duration: 0.32).delay(delay + 0.16)) { swing = 180 }
        }
    }
}

/// The padlock's shackle: two legs and the arch over them; the legs sit on the
/// rect's left and right edges.
private struct Shackle: Shape {
    func path(in r: CGRect) -> Path {
        let radius = r.width / 2
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + radius))
        p.addArc(tangent1End: CGPoint(x: r.minX, y: r.minY), tangent2End: CGPoint(x: r.midX, y: r.minY),
                 radius: radius)
        p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.minY), tangent2End: CGPoint(x: r.maxX, y: r.minY + radius),
                 radius: radius)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        return p
    }
}

/// Secure Mode's strip under the brow, below the padlock: "Secure Mode" and the
/// state on a green or red tag, centered — as it's switched, and again on the
/// first copy it doesn't save. A click on "enabled" turns it off.
struct SecureStrip: View {
    let note: NotchState.SecureNote
    var onTurnOff: () -> Void

    static let height: CGFloat = 34

    var body: some View {
        let on = note == .enabled
        let tint = on ? Color.capeGreen : Color.capeRed
        HStack(spacing: 7) {
            Text("Secure Mode")
                .font(.system(size: 11.5, weight: .semibold))
            Text(on ? String(localized: "enabled") : String(localized: "disabled"))
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(tint)
                .padding(.horizontal, 7).padding(.vertical, 2.5)
                // Rounded corners like the brow's buttons, not a pill.
                .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(tint.opacity(0.22)))
        }
        .lineLimit(1)
        .fixedSize()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(.white)
        .contentShape(Rectangle())
        .onTapGesture { if on { onTurnOff() } }
    }
}
