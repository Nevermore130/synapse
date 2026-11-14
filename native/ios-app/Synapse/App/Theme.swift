import SwiftUI
import UIKit

/// What each of the console's colours is for (the colours themselves are `Palette`'s). The app is dark
/// only, so each has one value. Cyan belongs to Synapse: its mark, the task card while it has the
/// phone, the links to what it can do. Amber is your turn, green is done, red is a problem. Text and
/// separators stay the system's own, so they follow Increase Contrast as the system's apps do.
enum Tint {
    static let accent = Palette.signal
    /// The ground under a cyan symbol or a cyan word.
    static let accentSoft = Color(hex: 0x08303C)
    static let accentLine = Palette.signal.opacity(0.4)
    /// The light a cyan block throws on the page around it.
    static let accentGlow = Palette.signal.opacity(0.28)
    /// Words and symbols on a block of cyan, green or red: the page's ink, as white does not read on them.
    static let onBright = Palette.ink

    static let amber = Palette.amber
    static let amberSoft = Color(hex: 0x33270A)
    static let amberInk = Color(hex: 0xFFD280)
    static let amberLine = Color(hex: 0x5C4410)

    static let green = Palette.green
    static let greenSoft = Color(hex: 0x0A2E20)
    static let greenInk = Color(hex: 0x8CF7C8)

    static let red = Palette.red
    static let redSoft = Color(hex: 0x3A1520)
    static let redInk = Color(hex: 0xFFA3B1)

    /// The one button a card is there for (Hold to Allow, Done): pale, with the page's ink on it.
    static let solid = Palette.text
    static let onSolid = Palette.ink

    /// The page everything stands on.
    static let page = Palette.ink
    /// A card or a list's rows on the page.
    static let surface = Palette.panel
    /// What stands on a card or floats over the page: a control, a field, your own bubble.
    static let surfaceRaised = Palette.panelRaised
    /// The hairline around a card, a control or a picture.
    static let line = Palette.hairline

    /// The conversations drawer: a shade off the page, so the chat's edge shows against it.
    static let sidebar = Color(hex: 0x070D14)
    static let sidebarSelected = Palette.signal.opacity(0.12)
    static let sidebarHeading = Palette.textFaint
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}
