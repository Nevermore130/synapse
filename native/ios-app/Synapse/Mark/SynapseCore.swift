import SwiftUI

extension EnvironmentValues {
    /// Something lies over the chat (the conversations drawer, Synapse's profile): the mark there is out of sight.
    @Entry var markCovered = false
}

/// What Synapse's mark does by itself at one moment.
enum CoreMotion: Equatable {
    case moving
    /// Out of sight: it keeps the frame it had, and goes on from there.
    case held
    /// Drawn standing still: the look has nothing that moves, the owner asked for less motion, or the
    /// phone spares itself (`DeviceStrain`).
    case atRest

    static func of(_ look: CoreLook, reduceMotion: Bool, phoneResting: Bool, covered: Bool, inFront: Bool) -> CoreMotion {
        if look.isStill || reduceMotion || phoneResting { return .atRest }
        return covered || !inFront ? .held : .moving
    }
}

/// Synapse's mark alive: its rings turn and its core breathes as the look says, and a tap sends one
/// ring out from the core. A new look fades in over the old one.
struct SynapseCore: View {
    var look: CoreLook
    /// Counts the taps on the mark.
    var pokes = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.markCovered) private var covered
    @State private var poked = Date.distantPast

    /// How long a tap's ring takes from the core to the outer ring.
    private static let pokeSeconds = 0.7

    var body: some View {
        ZStack {
            TimelineView(.animation(paused: motion != .moving)) { timeline in
                SynapseMark(look: look, phase: phase(at: timeline.date))
            }
            .id(look)
            .transition(.opacity)
        }
        .animation(.easeInOut(duration: 0.25), value: look)
        .sensoryFeedback(.impact(weight: .light), trigger: pokes)
        .onChange(of: pokes) { poked = .now }
    }

    private var motion: CoreMotion {
        .of(look, reduceMotion: reduceMotion, phoneResting: DeviceStrain.shared.resting, covered: covered, inFront: scenePhase == .active)
    }

    private func phase(at date: Date) -> MarkPhase {
        if motion == .atRest { return .still }
        var phase = look.phase(at: date.timeIntervalSinceReferenceDate)
        let sincePoke = date.timeIntervalSince(poked)
        if sincePoke < Self.pokeSeconds { phase.ripples.append(sincePoke / Self.pokeSeconds) }
        return phase
    }
}
