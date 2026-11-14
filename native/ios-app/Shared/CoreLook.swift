import SwiftUI

/// How Synapse's mark is drawn for one state: its colour, what its rings look like and how they move.
struct CoreLook: Hashable {
    enum Ring: Hashable {
        /// Two arcs that end in terminals, facing each other across the core: at rest, thinking, asking.
        case terminals
        /// Short dashes all the way round: weighing a step up.
        case dashed
        /// One arc going round a faint track: acting on the phone.
        case sweep
        /// Whole circles: done.
        case closed
        /// One arc with a wide gap: something is wrong.
        case broken
    }

    var tone: Color
    var ring = Ring.terminals
    /// An empty core: Synapse is not the one acting (paused, the phone is yours, out of reach).
    var hollowCore = false
    /// Turns a second of the inner ring; the outer one goes the other way at a third of that.
    var spin = 0.0
    /// Breaths a second of the core.
    var pulse = 0.0
    /// Rings leave the core, one a second: Synapse has something to say.
    var ripples = false

    var isStill: Bool { spin == 0 && pulse == 0 && !ripples }
}

extension CoreLook {
    static let ready = CoreLook(tone: Palette.signal, spin: 0.04, pulse: 0.2)
    static let thinking = CoreLook(tone: Palette.signal, spin: 0.3, pulse: 0.9)
    static let working = CoreLook(tone: Palette.signal, ring: .sweep, spin: 0.7, pulse: 0.45)
    static let checking = CoreLook(tone: Palette.signal, ring: .dashed, spin: 0.12, pulse: 0.5)
    static let needsYou = CoreLook(tone: Palette.amber, pulse: 1.1)
    static let yourTurn = CoreLook(tone: Palette.amber, hollowCore: true, pulse: 0.3)
    static let done = CoreLook(tone: Palette.green, ring: .closed, pulse: 0.3)
    static let failed = CoreLook(tone: Palette.red, ring: .broken, pulse: 1.4)
    static let unreachable = CoreLook(tone: Palette.red, ring: .broken, hollowCore: true, spin: 0.03)
    static let paused = CoreLook(tone: Palette.textFaint, hollowCore: true)
    static let listening = CoreLook(tone: Palette.signal, spin: 0.08, pulse: 1)
    static let speaking = CoreLook(tone: Palette.signal, spin: 0.08, pulse: 0.5, ripples: true)
    static let greeting = CoreLook(tone: Palette.signal, spin: 0.15, pulse: 0.5, ripples: true)
}

/// Where the mark's moving parts stand at one moment.
struct MarkPhase: Equatable {
    /// How far the inner and the outer ring have turned, in turns clockwise.
    var innerTurn = 0.0
    var outerTurn = 0.0
    /// 0 with the core at rest, 1 at its fullest.
    var breath = 0.0
    /// Rings on their way out from the core: 0 as one leaves, 1 as it reaches the outer ring.
    var ripples: [Double] = []

    static let still = MarkPhase()
}

extension CoreLook {
    /// A ring takes this long from the core to the outer ring, so two are on the way at once.
    static let rippleSeconds = 2.0

    /// The mark `time` seconds on. A look that stands still is at `MarkPhase.still` throughout.
    func phase(at time: TimeInterval) -> MarkPhase {
        MarkPhase(innerTurn: Self.fraction(time * spin),
                  outerTurn: -Self.fraction(time * spin / 3),
                  breath: pulse == 0 ? 0 : (1 - cos(2 * .pi * time * pulse)) / 2,
                  ripples: ripples ? [0, 0.5].map { Self.fraction(time / Self.rippleSeconds + $0) } : [])
    }

    private static func fraction(_ value: Double) -> Double { value - value.rounded(.down) }
}
