import SwiftUI
import UIKit

/// The console's display face: the system's monospaced design, for prominent text only (page titles,
/// session names, the Live Activity's labels and counts); what is read at length keeps the system's
/// text face. It is one face in every language: Chinese falls back to the system's own by itself.
enum Prominent {
    /// A text style's size at the default text size, to scale from: the preferred font's own size is
    /// already scaled for the text size in use.
    private static func baseSize(_ style: UIFont.TextStyle) -> CGFloat {
        UIFont.preferredFont(forTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)).pointSize
    }

    /// The display face at a text style's size, scaling with Dynamic Type.
    static func font(_ style: Font.TextStyle, _ weight: Font.Weight = .semibold) -> Font {
        .system(style, design: .monospaced, weight: weight)
    }

    /// The display face at a size of its own, for a page's one large line, growing with `style` under Dynamic Type.
    static func font(size: CGFloat, relativeTo style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        .system(size: UIFontMetrics(forTextStyle: style.uiKit).scaledValue(for: size), weight: weight, design: .monospaced)
    }

    /// The display face for UIKit's own text (a navigation bar's title).
    static func uiFont(_ style: UIFont.TextStyle, _ weight: UIFont.Weight) -> UIFont {
        UIFontMetrics(forTextStyle: style).scaledFont(for: .monospacedSystemFont(ofSize: baseSize(style), weight: weight))
    }
}

private extension Font.TextStyle {
    var uiKit: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }
}
