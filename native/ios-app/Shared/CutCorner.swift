import SwiftUI

/// The console's panel shape: a rectangle with its top leading and bottom trailing corners cut off at
/// 45°, and the other two barely rounded. Cards, buttons, bubbles and Synapse's picture all take it.
struct CutCorner: InsettableShape {
    /// How far along each edge the cut starts. A cut never takes more than half the shorter side.
    var cut: CGFloat
    private var inset: CGFloat = 0

    /// The radius of the two corners that are not cut.
    private static let softening: CGFloat = 2
    /// How much shorter a cut gets for each point the shape is inset, so the cut edge stays parallel
    /// to itself: 1 - tan(22.5°).
    private static let insetShare = 0.586

    init(cut: CGFloat) { self.cut = cut }

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: inset, dy: inset)
        let cut = min(max(cut - inset * Self.insetShare, 0), min(rect.width, rect.height) / 2)
        let soft = min(Self.softening, cut)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.maxY), radius: soft)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cut))
        path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.maxY), tangent2End: CGPoint(x: rect.minX, y: rect.minY), radius: soft)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
        path.closeSubpath()
        return path
    }

    func inset(by amount: CGFloat) -> CutCorner {
        var shape = self
        shape.inset += amount
        return shape
    }
}

/// The console's shapes, named for what they hold, so one kind of thing is cut alike everywhere.
extension Shape where Self == CutCorner {
    /// A chip or a tag: a few words on one line, or a small symbol's tile.
    static var chip: CutCorner { CutCorner(cut: 6) }
    /// A square control, or a pill.
    static var key: CutCorner { CutCorner(cut: 10) }
    /// A button as wide as its row.
    static var button: CutCorner { CutCorner(cut: 12) }
    /// A card.
    static var card: CutCorner { CutCorner(cut: 18) }
}
