// The Lock Screen card's ground, the talk's light, and the island's word on how much room it has.
import SwiftUI
import WidgetKit

/// Synapse's brand band: its cyans from deep to pale, left to right. The island's glow while you talk
/// with Synapse and the talk's marks in the app draw it.
enum BrandBand {
    static let colours = [Palette.signalDeep, Color(hex: 0x12B8D6), Palette.signal, Color(hex: 0x8CF5FF)]
}

/// While you talk with Synapse: the brand band low in the expanded island, rising out of its bottom edge
/// and fading upward and toward the sides. Plain gradients and masks, no blur, so nothing in it asks
/// for an effect a Live Activity may not draw. Seen in the simulator only so far, not on a phone.
struct TalkGlow: View {
    var body: some View {
        LinearGradient(colors: BrandBand.colours, startPoint: .leading, endPoint: .trailing)
            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .white.opacity(0.35), location: 0.45),
                                         .init(color: .white, location: 1)], startPoint: .top, endPoint: .bottom))
            .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .white, location: 0.22),
                                         .init(color: .white, location: 0.78), .init(color: .clear, location: 1)],
                                 startPoint: .leading, endPoint: .trailing))
            .frame(height: 30)
            .accessibilityHidden(true)
    }
}

/// The Lock Screen card's ground: the console's panel, ruled like the app's pages, with a soft light in
/// the state's colour behind the mark. It stands still: a Live Activity may not run an animation of
/// its own.
struct CardGround: View {
    var tone: Color
    /// The mark's middle, from the card's top-left corner, and its side.
    var markMiddle: CGPoint
    var markSide: CGFloat

    var body: some View {
        let reach = markSide * 1.3
        ZStack {
            Palette.panel
            BlueprintGrid(spacing: 16).stroke(Palette.gridLine, lineWidth: 1)
            RadialGradient(colors: [tone.opacity(0.28), .clear], center: .center, startRadius: 0, endRadius: reach)
                .frame(width: reach * 2, height: reach * 2)
                .position(markMiddle)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Whether the island is short of room (the phone on its side, a second Live Activity beside ours):
/// each block must then fit a circle 28 points across. The system says so from iOS 27; the app's own
/// preview says so itself.
private struct NarrowIslandPreviewKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var narrowIslandPreview: Bool {
        get { self[NarrowIslandPreviewKey.self] }
        set { self[NarrowIslandPreviewKey.self] = newValue }
    }
}

struct LimitedWidth<Content: View>: View {
    @Environment(\.narrowIslandPreview) private var preview
    @ViewBuilder var content: (Bool) -> Content

    var body: some View {
        if preview {
            content(true)
        } else {
            #if compiler(>=6.4)
            if #available(iOS 27.0, *) {
                System(content: content)
            } else {
                content(false)
            }
            #else
            content(false)
            #endif
        }
    }

    // The width signal is in the iOS 27 SDK (Xcode 27, Swift 6.4). An older Xcode builds without it,
    // and the island then lays out as if it always had its full width.
    #if compiler(>=6.4)
    @available(iOS 27.0, *)
    private struct System: View {
        @Environment(\.isDynamicIslandLimitedInWidth) private var limited
        var content: (Bool) -> Content
        var body: some View { content(limited) }
    }
    #endif
}
