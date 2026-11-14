import SwiftUI

/// Synapse's colours: a near-black console lit by one cyan signal. The app's screens, the Live Activity
/// and the mark all draw from this one table.
enum Palette {
    /// The page.
    static let ink = Color(hex: 0x04070C)
    /// A panel on the page, and a control standing on a panel.
    static let panel = Color(hex: 0x0A121B)
    static let panelRaised = Color(hex: 0x111D29)
    /// Synapse's own cyan, and a deeper one where it fills an area.
    static let signal = Color(hex: 0x19E6FF)
    static let signalDeep = Color(hex: 0x0A8FA8)
    /// Waiting for you, done, a problem.
    static let amber = Color(hex: 0xFFB020)
    static let green = Color(hex: 0x2BF5A0)
    static let red = Color(hex: 0xFF4D6A)
    static let text = Color(hex: 0xE6F4F8)
    static let textDim = Color(hex: 0x8CA2AE)
    static let textFaint = Color(hex: 0x5B6E7A)
    /// The line round a panel, and the fainter one that rules the page's grid.
    static let hairline = signal.opacity(0.24)
    static let gridLine = signal.opacity(0.05)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
