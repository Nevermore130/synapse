// The Live Activity's colours, type and motion in one place. `ActivityMotion.phase` and the row
// transition are taken from leepokai/Codync (commit 848070d, apps/ios/Kit/Sources/CodyncKit/Design/
// Motion.swift and ActivityCards.swift), Copyright 2026 Po Kai Lee, Apache License 2.0. See
// THIRD_PARTY_NOTICES.md.
import SwiftUI

/// What a piece of the Live Activity is coloured by. Each face picks one; the surface's palette says
/// which colour that is.
enum ActivityTone: Hashable {
    /// Secondary: the app's name while working, the meta values, most subtitles.
    case quiet
    /// The text colour itself.
    case plain
    case accent, approval, done, problem
    /// The approval's reason line: white on the card, dimmed on the island.
    case reason
}

/// The Lock Screen card stands on the console's panel; the Dynamic Island is always black.
enum ActivitySurface { case lockScreen, island }

struct ActivityPalette {
    var text = Palette.text
    var quiet: Color
    var accent: Color
    var approval: Color
    var done: Color
    var problem: Color
    var reason: Color
    /// Secondary buttons (Don't Allow, Open Synapse) and the answer on its way.
    var buttonFill: Color
    /// The steps gone through (the one under way included), and those still to come.
    var segmentDone: Color
    /// A step with a failed action.
    var segmentFailed: Color
    var track: Color
    /// The one main button (Allow, Continue): Synapse's cyan with dark words.
    var primaryFill: Color
    var primaryText: Color

    func color(_ tone: ActivityTone) -> Color {
        switch tone {
        case .quiet: quiet
        case .plain: text
        case .accent: accent
        case .approval: approval
        case .done: done
        case .problem: problem
        case .reason: reason
        }
    }
}

/// Every colour, font and size the Live Activity draws with.
struct ActivityTheme {
    /// One palette for the card and the island, both dark: cyan is Synapse's own business, amber waits
    /// for your answer, green is done, red is a problem and the square in Stop.
    static let console = ActivityPalette(
        quiet: Palette.textDim, accent: Palette.signal, approval: Palette.amber, done: Palette.green,
        problem: Palette.red, reason: Palette.textDim, buttonFill: .white.opacity(0.14),
        segmentDone: Palette.signal, segmentFailed: Palette.red, track: .white.opacity(0.16),
        primaryFill: Palette.signal, primaryText: Palette.ink)
    var lock = console
    var island = console
    static let red = Palette.red
    /// What lies under the card: the system is told this colour, and the app's previews lay it there themselves.
    var lockBackground = Palette.panel
    /// The edge of the screenshot on the card.
    var shotEdge = Palette.hairline
    /// The island's outline, always: the system draws it only over a dark background.
    var outline = Palette.signal

    /// Words are in the system's text face, which every language the app speaks has. What is read as a
    /// reading off an instrument (which step, which app, a count, a time, a code) is in the console's
    /// monospaced face.
    private static func words(_ size: CGFloat, _ weight: Font.Weight) -> Font { .system(size: size, weight: weight) }
    private static func reading(_ size: CGFloat, _ weight: Font.Weight) -> Font { .system(size: size, weight: weight, design: .monospaced) }

    /// Which step this is, over the title ("Step 2 of 5"), and the app beside it.
    var kicker: Font { Self.reading(12, .semibold) }
    var place: Font { Self.reading(12, .medium) }
    /// A question or a thing to do: 20 points, bold.
    var title: Font { Self.words(20, .bold) }
    /// What the step under way does, and a finished run's title: 19 points, semibold.
    var step: Font { Self.words(19, .semibold) }
    /// What Synapse is up to on a short Lock Screen card ("Synapse's asleep", "Synapse's done"): the card's main
    /// line, large enough to read at a glance on the Lock Screen (ESP-467).
    var status: Font { Self.words(24, .bold) }
    var subtitle: Font { Self.words(13, .medium) }
    var button: Font { Self.words(15, .semibold) }
    /// The compact island's top line (what the task is doing), or its count when nothing is said.
    var compact: Font { Self.words(13, .semibold) }
    /// Under it: the count ("2/5", "Step 7").
    var compactCount: Font { Self.reading(11, .medium) }
    /// Short of room: the count and the countdown inside the 28-point circle.
    var narrowCount: Font { Self.reading(11, .semibold) }
    var narrowTimer: Font { Self.reading(10, .semibold) }
    /// The pairing code in the compact island.
    var compactCode: Font { Self.reading(13, .bold) }
    /// Times and countdowns.
    var value: Font { Self.reading(14, .semibold) }
    /// The pairing code, large.
    var code: Font { Self.reading(40, .bold) }

    func palette(_ surface: ActivitySurface) -> ActivityPalette { surface == .lockScreen ? lock : island }

    static var current: ActivityTheme { ActivityTheme() }
}

enum ActivityMotion {
    /// A phase change (working, needs you, done): a soft spring that finishes well inside the 2 s iOS
    /// gives Live Activity updates.
    static let phase = Animation.spring(duration: 0.6, bounce: 0.3)
    /// A new step within the same phase: its words blend into the old ones where they stand. No bounce.
    static let step = Animation.easeOut(duration: 0.35)
    /// A new state's mark fades in over the old one where it stands: no movement and no bounce.
    static let pose = Animation.easeInOut(duration: 0.35)
}

extension AnyTransition {
    /// Rows a new phase brings (the buttons, the step line): rise and fade in.
    static var activityRow: AnyTransition {
        .asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity)
    }
}
