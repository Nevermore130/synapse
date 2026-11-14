import SwiftUI
import XCTest
@testable import Synapse

/// Synapse's mark: what it looks like in each state, how its parts move, and when it holds still.
final class CoreLookTests: XCTestCase {
    /// What a picture of the mark standing still can show.
    private struct Still: Hashable {
        var tone: Color
        var ring: CoreLook.Ring
        var hollowCore: Bool

        init(_ look: CoreLook) {
            tone = look.tone
            ring = look.ring
            hollowCore = look.hollowCore
        }
    }

    func testWaitingForTheOwnerIsAmberDoneIsGreenAndAProblemIsRed() {
        XCTAssertEqual(PokiMood.needsYou.look.tone, Palette.amber)
        XCTAssertEqual(PokiMood.yourTurn.look.tone, Palette.amber)
        XCTAssertEqual(PokiMood.done.look.tone, Palette.green)
        XCTAssertEqual(PokiMood.tripped.look.tone, Palette.red)
        XCTAssertEqual(PokiMood.cantReach.look.tone, Palette.red)
        XCTAssertEqual(PokiMood.onYourPhone.look.tone, Palette.signal)
    }

    /// The Live Activity and the avatars draw the mark standing still, so the states they must tell
    /// apart at a glance differ in colour, ring or core, not only in how they move.
    func testTheStatesAStillPictureShowsAreToldApartWithoutMotion() {
        let stills = [CoreLook.working, .checking, .needsYou, .yourTurn, .done, .failed, .unreachable, .paused].map(Still.init)
        XCTAssertEqual(Set(stills).count, stills.count)
    }

    func testTheLiveActivityDrawsThePhasesInTheirOwnLooks() {
        XCTAssertEqual(PokiState(phase: .working, headline: "Tap “Send”", thumbnailVersion: 0).face.look, .working)
        XCTAssertEqual(PokiState(phase: .done, headline: "Done", thumbnailVersion: 0).face.look, .done)
        XCTAssertEqual(PokiState(phase: .problem, headline: "Runner Stopped", thumbnailVersion: 0).face.look, .failed)
        XCTAssertEqual(PokiState(phase: .idle, headline: "Ready", thumbnailVersion: 0).face.look, .ready)
        XCTAssertEqual(PokiState(phase: .working, headline: "Tap “Send”", thumbnailVersion: 0).face(stale: true).look, .paused,
                       "a run that stopped updating no longer looks at work")
    }

    func testALookWithNothingMovingStaysAtRest() {
        XCTAssertTrue(CoreLook.paused.isStill)
        for time in [0, 0.4, 17.25, 3600.5] { XCTAssertEqual(CoreLook.paused.phase(at: time), .still) }
    }

    func testTheRingsTurnOppositeWaysAndTheCoreBreathesFromRestToFull() {
        let look = CoreLook.thinking
        for time in stride(from: 0.0, to: 20, by: 0.37) {
            let phase = look.phase(at: time)
            XCTAssertTrue((0..<1).contains(phase.innerTurn), "\(time)")
            XCTAssertTrue((-1...0).contains(phase.outerTurn), "\(time)")
            XCTAssertTrue((0...1).contains(phase.breath), "\(time)")
        }
        XCTAssertEqual(look.phase(at: 0).breath, 0, accuracy: 1e-9)
        XCTAssertEqual(look.phase(at: 0.5 / look.pulse).breath, 1, accuracy: 1e-9)
        XCTAssertEqual(look.phase(at: 1 / look.pulse).breath, 0, accuracy: 1e-9)
    }

    func testASpeakingMarkKeepsTwoRingsOnTheWayHalfTheDistanceApart() {
        for time in stride(from: 0.0, to: 10, by: 0.31) {
            let ripples = CoreLook.speaking.phase(at: time).ripples
            XCTAssertEqual(ripples.count, 2)
            XCTAssertTrue(ripples.allSatisfy { (0..<1).contains($0) }, "\(time)")
            XCTAssertEqual(abs(ripples[0] - ripples[1]), 0.5, accuracy: 1e-9)
        }
        XCTAssertTrue(CoreLook.thinking.phase(at: 3).ripples.isEmpty)
    }

    func testTheMarkMovesOnlyInSightOnAPhoneAtEase() {
        func motion(_ look: CoreLook = .thinking, reduceMotion: Bool = false, phoneResting: Bool = false,
                    covered: Bool = false, inFront: Bool = true) -> CoreMotion {
            .of(look, reduceMotion: reduceMotion, phoneResting: phoneResting, covered: covered, inFront: inFront)
        }
        XCTAssertEqual(motion(), .moving)
        XCTAssertEqual(motion(covered: true), .held, "behind the drawer it keeps its frame")
        XCTAssertEqual(motion(inFront: false), .held, "in the background it keeps its frame")
        XCTAssertEqual(motion(reduceMotion: true), .atRest)
        XCTAssertEqual(motion(phoneResting: true), .atRest, "Low Power Mode and heat")
        XCTAssertEqual(motion(.paused), .atRest, "a look with nothing that moves")
        XCTAssertEqual(motion(reduceMotion: true, covered: true), .atRest)
    }
}
