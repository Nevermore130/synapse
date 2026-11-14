// Draws the pictures of Synapse that must be files, with the code that draws the mark in the app
// (Shared/SynapseMark.swift), so they and the mark are one drawing. make-assets.sh compiles this with
// those files and runs it:
//   draw-artwork icon <output.png> <side in pixels>   the app icon: the mark on its tile, no transparency
//   draw-artwork mark <output.png> <side in pixels>   the mark on a clear ground, for the launch screen
import AppKit
import SwiftUI

@main
struct DrawArtwork {
    @MainActor
    static func main() throws {
        let arguments = CommandLine.arguments
        guard arguments.count == 4, let side = Int(arguments[3]), let picture = Picture(rawValue: arguments[1]) else {
            FileHandle.standardError.write(Data("usage: draw-artwork icon|mark <output.png> <side in pixels>\n".utf8))
            exit(2)
        }
        try picture.png(side: side).write(to: URL(fileURLWithPath: arguments[2]))
    }
}

enum Picture: String {
    case icon, mark

    enum Failure: Error { case notDrawn }

    @MainActor
    func png(side: Int) throws -> Data {
        switch self {
        case .icon: try Self.png(of: SynapseBadge(margin: SynapseBadge.iconMargin), side: side, alpha: .noneSkipLast)
        // The mark's glow reaches a little past its rings: the border keeps it whole.
        case .mark: try Self.png(of: SynapseMark().padding(CGFloat(side) * 0.08), side: side, alpha: .premultipliedLast)
        }
    }

    /// The view as a square picture. An app icon may carry no transparency, so it is drawn without an
    /// alpha channel.
    @MainActor
    private static func png(of view: some View, side: Int, alpha: CGImageAlphaInfo) throws -> Data {
        let renderer = ImageRenderer(content: view.frame(width: CGFloat(side), height: CGFloat(side)))
        renderer.scale = 1
        guard let drawn = renderer.cgImage,
              let canvas = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                                     space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: alpha.rawValue)
        else { throw Failure.notDrawn }
        canvas.draw(drawn, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let picture = canvas.makeImage(),
              let data = NSBitmapImageRep(cgImage: picture).representation(using: .png, properties: [:])
        else { throw Failure.notDrawn }
        return data
    }
}
