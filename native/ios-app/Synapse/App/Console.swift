import SwiftUI

// The console's own surfaces: what floats over a page (the top bar's buttons, the message field, the
// suggestion pills, a card that asks for an answer) and what every page stands on. The system's own
// bars, sheets and menus are left as iOS draws them.

extension View {
    /// A control or a card that floats over the page, in `shape`: the page shows through it blurred and
    /// darkened, inside a hairline. `tone` colours it when the surface itself says something: cyan for
    /// Synapse's own button, amber for a card that waits for you.
    func consoleSurface<S: InsettableShape>(in shape: S, tone: Color? = nil) -> some View {
        modifier(ConsoleSurface(shape: shape, tone: tone))
    }
}

private struct ConsoleSurface<S: InsettableShape>: ViewModifier {
    var shape: S
    var tone: Color?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    /// How much of the panel's colour lies over the blurred page.
    private static var panelShare: Double { 0.72 }
    private static var toneShare: Double { 0.07 }

    func body(content: Content) -> some View {
        content
            .background { ground }
            .overlay(shape.strokeBorder(edge, lineWidth: 1))
    }

    @ViewBuilder private var ground: some View {
        ZStack {
            if reduceTransparency {
                shape.fill(Tint.surfaceRaised)
            } else {
                shape.fill(.ultraThinMaterial)
                shape.fill(Tint.surfaceRaised.opacity(Self.panelShare))
            }
            if let tone { shape.fill(tone.opacity(Self.toneShare)) }
        }
    }

    private var edge: Color {
        let firm = contrast == .increased
        if let tone { return tone.opacity(firm ? 0.9 : 0.55) }
        return firm ? Palette.signal.opacity(0.6) : Tint.line
    }
}

/// A list on the console: its rows on the panel's colour, over the console's own ground.
struct ConsoleList<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View { List { content.listRowBackground(Tint.surface) }.consoleGround() }
}

/// A form on the console, drawn as `ConsoleList` draws a list.
struct ConsoleForm<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View { Form { content.listRowBackground(Tint.surface) }.consoleGround() }
}

private extension View {
    func consoleGround() -> some View {
        scrollContentBackground(.hidden).background { ConsoleBackdrop() }
    }
}

/// What every page stands on: the page's ink, ruled like a blueprint towards the bottom, where
/// Synapse's cyan rises from the edge. How strong that light is says where you are. Nothing in it
/// moves by itself; a change of place fades.
struct ConsoleBackdrop: View {
    var light = Light.page

    /// How strongly the cyan shows at the bottom edge.
    enum Light: Double {
        /// A page of settings, a list.
        case page = 0.08
        /// Behind a conversation.
        case conversation = 0.1
        /// Behind a conversation while Synapse works in it.
        case working = 0.18
        /// The home page.
        case home = 0.26
    }

    private static let gridSpacing: CGFloat = 28
    /// How far up the page the light reaches, as a share of the page's height.
    private static let reach = 0.62

    var body: some View {
        ZStack {
            Tint.page
            BlueprintGrid(spacing: Self.gridSpacing)
                .stroke(Palette.gridLine, lineWidth: 1)
                .mask(LinearGradient(colors: [.clear, .black], startPoint: UnitPoint(x: 0.5, y: 1 - Self.reach), endPoint: .bottom))
            EllipticalGradient(colors: [Palette.signal.opacity(light.rawValue), Palette.signalDeep.opacity(light.rawValue / 3), .clear],
                               center: .bottom, startRadiusFraction: 0, endRadiusFraction: Self.reach)
                .animation(.easeInOut(duration: 0.6), value: light)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
