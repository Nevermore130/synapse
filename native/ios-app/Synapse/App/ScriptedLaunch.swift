import Foundation

/// A launch that a script started: the in-app tests, and the screenshot and check scripts, which all
/// pass `-poki…` arguments. Nobody is there to go through a guide or to answer a question from iOS,
/// and an unanswered question stays over every screen the script opens.
enum ScriptedLaunch {
    static func isOn(arguments: [String: Any] = arguments(),
                     environment: [String: String] = ProcessInfo.processInfo.environment) -> Bool {
        environment["XCTestBundlePath"] != nil || arguments.keys.contains { $0.hasPrefix("poki") }
    }

    /// What the launch was given on its command line, by name.
    static func arguments(of defaults: UserDefaults = .standard) -> [String: Any] {
        defaults.volatileDomain(forName: UserDefaults.argumentDomain)
    }
}
