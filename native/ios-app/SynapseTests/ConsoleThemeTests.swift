import SwiftUI
import XCTest
@testable import Synapse

/// The console's look: what is written on each ground can be read, and the cut shape keeps to its frame.
@MainActor
final class ConsoleThemeTests: XCTestCase {
    /// The least contrast WCAG 2 asks of text that is read.
    private static let readable = 4.5

    func testInkOnTheBrightBlocksCanBeRead() {
        for (name, block) in [("cyan", Tint.accent), ("green", Tint.green), ("red", Tint.red), ("amber", Tint.amber)] {
            XCTAssertGreaterThanOrEqual(contrast(Tint.onBright, on: block), Self.readable, "ink on \(name)")
        }
        XCTAssertGreaterThanOrEqual(contrast(Tint.onSolid, on: Tint.solid), Self.readable)
    }

    /// The reason the bright blocks carry ink: white on them is too faint to read.
    func testWhiteOnCyanCannotBeRead() {
        XCTAssertLessThan(contrast(.white, on: Tint.accent), Self.readable)
    }

    func testWordsOnTheDarkGroundsCanBeRead() {
        let grounds = [("page", Tint.page), ("card", Tint.surface), ("control", Tint.surfaceRaised), ("drawer", Tint.sidebar),
                       ("your bubble", Tint.accentSoft), ("amber chip", Tint.amberSoft)]
        for (name, ground) in grounds {
            XCTAssertGreaterThanOrEqual(contrast(Palette.text, on: ground), Self.readable, "text on the \(name)")
            XCTAssertGreaterThanOrEqual(contrast(Palette.textDim, on: ground), Self.readable, "dim text on the \(name)")
        }
        XCTAssertGreaterThanOrEqual(contrast(Tint.accent, on: Tint.accentSoft), Self.readable)
        XCTAssertGreaterThanOrEqual(contrast(Tint.amberInk, on: Tint.amberSoft), Self.readable)
        XCTAssertGreaterThanOrEqual(contrast(Tint.greenInk, on: Tint.greenSoft), Self.readable)
        XCTAssertGreaterThanOrEqual(contrast(Tint.redInk, on: Tint.redSoft), Self.readable)
    }

    func testThePageIsLitMostAtHomeAndLeastUnderAList() {
        let lights: [ConsoleBackdrop.Light] = [.page, .conversation, .working, .home]
        XCTAssertEqual(lights.map(\.rawValue), lights.map(\.rawValue).sorted())
        XCTAssertEqual(Set(lights.map(\.rawValue)).count, lights.count, "each place has a light of its own")
    }

    func testTheCutShapeCutsTwoOppositeCornersAndKeepsItsFrame() {
        let frame = CGRect(x: 0, y: 0, width: 100, height: 60)
        let path = CutCorner(cut: 12).path(in: frame)
        XCTAssertEqual(path.boundingRect, frame)
        XCTAssertFalse(path.contains(CGPoint(x: 3, y: 3)), "the top leading corner is cut")
        XCTAssertFalse(path.contains(CGPoint(x: 97, y: 57)), "the bottom trailing corner is cut")
        XCTAssertTrue(path.contains(CGPoint(x: 97, y: 3)), "the top trailing corner stays")
        XCTAssertTrue(path.contains(CGPoint(x: 3, y: 57)), "the bottom leading corner stays")
    }

    func testACutNeverTakesMoreThanHalfTheShorterSide() {
        let frame = CGRect(x: 0, y: 0, width: 100, height: 20)
        let path = CutCorner(cut: 80).path(in: frame)
        XCTAssertEqual(path.boundingRect, frame)
        XCTAssertTrue(path.contains(CGPoint(x: 50, y: 10)))
    }

    func testAnInsetShapeStaysInsideTheShapeItCameFrom() {
        let frame = CGRect(x: 0, y: 0, width: 100, height: 60)
        let outer = CutCorner(cut: 12).path(in: frame)
        let inner = CutCorner(cut: 12).inset(by: 4).path(in: frame)
        XCTAssertEqual(inner.boundingRect, frame.insetBy(dx: 4, dy: 4))
        for corner in [CGPoint(x: 15, y: 5), CGPoint(x: 5, y: 15), CGPoint(x: 95, y: 45), CGPoint(x: 85, y: 55)] {
            XCTAssertTrue(!inner.contains(corner) || outer.contains(corner), "\(corner) is inside the inset shape but outside the shape")
        }
    }

    // MARK: Contrast

    /// The contrast between two opaque colours as WCAG 2 defines it: 1 for none, 21 for black on white.
    private func contrast(_ ink: Color, on ground: Color) -> Double {
        let light = max(luminance(ink), luminance(ground)), dark = min(luminance(ink), luminance(ground))
        return (light + 0.05) / (dark + 0.05)
    }

    private func luminance(_ colour: Color) -> Double {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        UIColor(colour).getRed(&red, green: &green, blue: &blue, alpha: nil)
        func linear(_ channel: CGFloat) -> Double {
            let value = Double(channel)
            return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}
