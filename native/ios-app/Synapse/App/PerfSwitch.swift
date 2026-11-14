import SwiftUI

/// Parts of the home page and the chat that can be turned off one at a time, to measure
/// on a phone what each costs to draw: `-pokiPerf pillsStill` or `-pokiPerf pillsStill,iconsPlaceholder`.
/// Debug builds only. A release build reads no argument and has every switch off, so it always draws
/// the app as designed.
enum PerfSwitch: String, CaseIterable {
    /// The suggestion rows do not go by themselves; a finger still moves them.
    case pillsStill
    /// Every app icon is the placeholder tile, with no lookup.
    case iconsPlaceholder

    // The earlier version of a change made to draw less, to compare the two on the same build.
    /// The suggestion rows ask for 120 frames a second again.
    case old120

    static func on(_ part: PerfSwitch) -> Bool { active.contains(part) }

    #if DEBUG
    private static let active: Set<PerfSwitch> = Set(
        (UserDefaults.standard.string(forKey: "pokiPerf") ?? "").split(separator: ",")
            .compactMap { PerfSwitch(rawValue: $0.trimmingCharacters(in: .whitespaces)) })
    #else
    private static let active: Set<PerfSwitch> = []
    #endif
}

extension View {
    /// `change` as it is, unless `part` is switched off: then the view goes without it.
    @ViewBuilder func unless<Changed: View>(_ part: PerfSwitch, _ change: (Self) -> Changed) -> some View {
        if PerfSwitch.on(part) { self } else { change(self) }
    }
}
