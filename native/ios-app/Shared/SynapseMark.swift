import SwiftUI

/// The mark's geometry in a square of `side` points: a thin outer ring, an inner ring of arcs, and the
/// core between them.
struct SynapseGlyph {
    var look: CoreLook
    var side: CGFloat

    /// Part of a ring: where it starts and how far it goes, in turns clockwise from three o'clock.
    private struct Arc {
        var start: Double
        var sweep: Double
        var end: Double { start + sweep }

        static func evenly(_ count: Int, sweep: Double, from start: Double = 0) -> [Arc] {
            (0..<count).map { Arc(start: start + Double($0) / Double(count), sweep: sweep) }
        }
    }

    private static let outerRadius = 0.44
    private static let innerRadius = 0.3
    private static let coreRadius = 0.12
    private static let terminalRadius = 0.062

    /// Round joins as well as caps: an arc starts with a move to its first point, and a mitred join
    /// there would draw a spike.
    var outerStroke: StrokeStyle { StrokeStyle(lineWidth: side * 0.024, lineCap: .round, lineJoin: .round) }
    var innerStroke: StrokeStyle { StrokeStyle(lineWidth: side * 0.068, lineCap: .round, lineJoin: .round) }
    var coreStroke: StrokeStyle { StrokeStyle(lineWidth: side * 0.04) }
    var rippleStroke: StrokeStyle { StrokeStyle(lineWidth: side * 0.02) }

    func outerRing(turn: Double) -> Path { ring(outerArcs, radius: Self.outerRadius, turn: turn) }
    func innerRing(turn: Double) -> Path { ring(innerArcs, radius: Self.innerRadius, turn: turn) }
    /// The whole circle the inner ring's arcs run on.
    var innerTrack: Path { circle(radius: Self.innerRadius) }

    /// The dots the inner ring's arcs end in.
    func terminals(turn: Double) -> Path {
        guard look.ring == .terminals else { return Path() }
        let radius = side * Self.terminalRadius
        return innerArcs.reduce(into: Path()) { path, arc in
            let middle = point(turns: arc.end + turn, radius: Self.innerRadius)
            path.addEllipse(in: CGRect(x: middle.x - radius, y: middle.y - radius, width: radius * 2, height: radius * 2))
        }
    }

    /// The core, `breath` of the way from rest to its fullest. An empty core does not breathe.
    func core(breath: Double) -> Path {
        circle(radius: Self.coreRadius * (look.hollowCore ? 0.9 : 1 + 0.16 * breath))
    }

    /// A ring on its way out: at the core's edge at 0, at the outer ring at 1.
    func ripple(progress: Double) -> Path {
        circle(radius: Self.coreRadius + (Self.outerRadius - Self.coreRadius) * progress)
    }

    private var innerArcs: [Arc] {
        switch look.ring {
        case .terminals: Arc.evenly(2, sweep: 0.34, from: 0.1)
        case .dashed: Arc.evenly(8, sweep: 0.07)
        case .sweep: [Arc(start: 0, sweep: 0.3)]
        case .closed: [Arc(start: 0, sweep: 1)]
        case .broken: [Arc(start: 0.1, sweep: 0.55)]
        }
    }

    private var outerArcs: [Arc] {
        switch look.ring {
        case .closed: [Arc(start: 0, sweep: 1)]
        case .broken: Arc.evenly(2, sweep: 0.16, from: 0.35)
        case .terminals, .dashed, .sweep: Arc.evenly(2, sweep: 0.42, from: 0.33)
        }
    }

    private var centre: CGPoint { CGPoint(x: side / 2, y: side / 2) }

    private func ring(_ arcs: [Arc], radius: Double, turn: Double) -> Path {
        arcs.reduce(into: Path()) { path, arc in
            path.move(to: point(turns: arc.start + turn, radius: radius))
            path.addArc(center: centre, radius: side * radius, startAngle: .radians(2 * .pi * (arc.start + turn)),
                        endAngle: .radians(2 * .pi * (arc.end + turn)), clockwise: false)
        }
    }

    private func circle(radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: centre.x - side * radius, y: centre.y - side * radius,
                               width: side * radius * 2, height: side * radius * 2))
    }

    private func point(turns: Double, radius: Double) -> CGPoint {
        let angle = 2 * Double.pi * turns
        return CGPoint(x: centre.x + side * radius * cos(angle), y: centre.y + side * radius * sin(angle))
    }
}

/// Synapse's mark: the picture of the state it is in. It stands still as given; the app moves it by
/// handing in a phase for each frame (`SynapseCore`).
struct SynapseMark: View {
    var look = CoreLook.ready
    var phase = MarkPhase.still

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let glyph = SynapseGlyph(look: look, side: side)
            ZStack {
                glyph.innerTrack.stroke(look.tone.opacity(0.14), style: glyph.innerStroke)
                ForEach(phase.ripples, id: \.self) { progress in
                    glyph.ripple(progress: progress).stroke(look.tone.opacity(0.6 * (1 - progress)), style: glyph.rippleStroke)
                }
                glyph.outerRing(turn: phase.outerTurn).stroke(look.tone.opacity(0.6), style: glyph.outerStroke)
                glyph.innerRing(turn: phase.innerTurn).stroke(look.tone, style: glyph.innerStroke)
                glyph.terminals(turn: phase.innerTurn).fill(look.tone)
                if look.hollowCore {
                    glyph.core(breath: phase.breath).stroke(look.tone, style: glyph.coreStroke)
                } else {
                    glyph.core(breath: phase.breath).fill(look.tone)
                }
            }
            .frame(width: side, height: side)
            .shadow(color: look.tone.opacity(0.35 + 0.3 * phase.breath), radius: side * 0.05)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// The mark on its dark tile, the page's grid behind it: the app's icon, and Synapse wherever a
/// square picture of it stands (beside a message, for an app with no icon of its own).
struct SynapseBadge: View {
    var look = CoreLook.ready
    /// The clear border round the mark, as a share of the tile's side.
    var margin = 0.12

    /// The app icon's border: iOS rounds an icon's corners, and the mark keeps well inside them.
    static let iconMargin = 0.17

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                Palette.ink
                RadialGradient(colors: [look.tone.opacity(0.3), .clear], center: .center, startRadius: 0, endRadius: side * 0.62)
                // Below about 40 points the grid's lines are noise.
                if side >= 40 {
                    BlueprintGrid(spacing: side / 8).stroke(Palette.signal.opacity(0.1), lineWidth: max(0.5, side / 512))
                }
                SynapseMark(look: look).padding(side * margin)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Ruled lines `spacing` points apart, both ways, counted from the middle.
struct BlueprintGrid: Shape {
    var spacing: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard spacing > 0 else { return path }
        for x in stride(from: rect.midX.truncatingRemainder(dividingBy: spacing), through: rect.maxX, by: spacing) {
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        for y in stride(from: rect.midY.truncatingRemainder(dividingBy: spacing), through: rect.maxY, by: spacing) {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}
