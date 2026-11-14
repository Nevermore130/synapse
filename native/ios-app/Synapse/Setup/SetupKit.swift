import SwiftUI

// The pieces a setup page is drawn from: the page itself, a card, the numbered instructions and the
// one main button. Colours are `Tint`'s (App/Theme.swift) and the system's own text colours.

extension View {
    /// The system text style nearest to `size`, so the text grows with Dynamic Type.
    func systemText(_ size: CGFloat, _ weight: Font.Weight = .regular) -> some View {
        let style: Font = switch size {
        case 26...: .title.bold()
        case 20..<26: .title3
        case 16.5..<20: .body
        case 14.5..<16.5: .subheadline
        case 12.5..<14.5: .footnote
        default: .caption
        }
        return font(weight == .regular ? style : style.weight(weight == .medium ? .medium : .semibold))
    }

    /// A card on a setup page: the panel's colour inside a hairline, in the console's cut shape.
    func panelCard() -> some View {
        background(Tint.surface, in: .card).overlay(CutCorner.card.strokeBorder(Tint.line, lineWidth: 1))
    }
}

/// A page on the console's own ground.
struct ConsolePage<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ZStack {
            ConsoleBackdrop()
            content
        }
        .foregroundStyle(Color(.label))
    }
}

/// The one main button on a page: Synapse's cyan with the page's ink on it, dimmed while it can't be used.
struct MainButton: View {
    var title: LocalizedStringKey
    var enabled = true
    var action: () -> Void
    var body: some View {
        Button(action: action) { Text(title) }
            .buttonStyle(SolidButtonStyle.synapse)
            .opacity(enabled ? 1 : 0.35)
            .disabled(!enabled)
    }
}

/// Numbered instructions, each number in the console's monospaced face.
struct NumberedLines: View {
    var lines: [String]
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(verbatim: String(format: "%02d", index + 1))
                        .font(.footnote.weight(.semibold).monospaced()).foregroundStyle(Tint.accent)
                    Text(LocalizedStringKey(line)).systemText(15)
                        .foregroundStyle(Color(.label))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
