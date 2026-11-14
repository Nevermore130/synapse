import XCTest
@testable import Synapse

/// A launch counts as scripted under XCTest or with any `-poki…` argument, and as a person's otherwise.
final class ScriptedLaunchTests: XCTestCase {
    func testALaunchWithNoArgumentsIsAPersons() {
        XCTAssertFalse(ScriptedLaunch.isOn(arguments: [:], environment: [:]))
    }

    func testAnArgumentOfTheAppsOwnMakesItScripted() {
        XCTAssertTrue(ScriptedLaunch.isOn(arguments: ["pokiScreen": "chat"], environment: [:]))
        XCTAssertTrue(ScriptedLaunch.isOn(arguments: ["pokiSample": "YES"], environment: [:]))
    }

    func testAnArgumentOfTheSystemsDoesNot() {
        XCTAssertFalse(ScriptedLaunch.isOn(arguments: ["AppleLanguages": ["zh-Hans"]], environment: [:]))
    }

    func testATestRunIsScripted() {
        XCTAssertTrue(ScriptedLaunch.isOn(arguments: [:], environment: ["XCTestBundlePath": "/tmp/SynapseTests.xctest"]))
        XCTAssertTrue(ScriptedLaunch.isOn(), "this very run")
    }
}
