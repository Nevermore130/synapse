import SwiftUI

/// The states Synapse can be in. Each has a status word (`status`) and a look for the mark (`look`).
enum PokiMood: String, CaseIterable {
    case ready, thinking
    case onYourPhone = "on-your-phone"
    case checking
    case needsYou = "needs-you"
    case yourTurn = "your-turn"
    case done, tripped, paused
    case cantReach = "cant-reach"
    case listening, speaking, hello

    /// The status word for this state, from the one table of them (`StatusWord`, Shared, which the
    /// widget extension reads too). Standard product language with no subject: "Ready", "Paused".
    var word: String { status.text }

    var status: StatusWord {
        switch self {
        case .ready: .ready
        case .thinking: .thinking
        case .onYourPhone: .running
        case .checking: .checking
        // A step waits for the owner's Allow (an approval).
        case .needsYou: .needsApproval
        case .yourTurn: .needsYourAction
        case .done: .done
        case .tripped: .error
        // The owner's pause: it starts again when you or an agent asks.
        case .paused: .paused
        case .cantReach: .disconnected
        case .listening: .listening
        case .speaking: .speaking
        case .hello: .notSetUp
        }
    }

    /// How the mark is drawn in this state.
    var look: CoreLook {
        switch self {
        case .ready: .ready
        case .thinking: .thinking
        case .onYourPhone: .working
        case .checking: .checking
        case .needsYou: .needsYou
        case .yourTurn: .yourTurn
        case .done: .done
        case .tripped: .failed
        case .paused: .paused
        case .cantReach: .unreachable
        case .listening: .listening
        case .speaking: .speaking
        case .hello: .greeting
        }
    }

    /// The mark's own colour: cyan while it is Synapse's business, amber when it waits for you, green
    /// for done, red for a problem, grey while paused.
    var dot: Color { look.tone }
}

/// What Synapse shows and says now.
struct PokiStatus: Equatable {
    var mood: PokiMood
    var word: String

    init(_ mood: PokiMood, word: String? = nil) {
        self.mood = mood
        self.word = word ?? mood.word
    }

    /// Read from what the app already knows, most pressing first: a live voice turn, a step waiting for
    /// your answer, a hand-over, a task under way, a problem, and at rest whether Synapse is on.
    @MainActor static func current(model: AppModel, chat: ChatModel) -> PokiStatus {
        // The demo conversation (`-pokiChat demo`) has no phone behind it: its own script says what shows.
        if chat.isDemo {
            if chat.demoAsk != nil { return PokiStatus(.needsYou) }
            if chat.running { return PokiStatus(running(chat.entries)) }
            return PokiStatus(DoneLinger.shared.showing ? .done : .ready)
        }
        if let sample = sample() { return sample }
        let voice = model.voice
        if voice.isOn, let talk = voice.talkState {
            switch talk {
            case .connecting, .failed: break
            case .thinking: return PokiStatus(.thinking)
            case .acting: return PokiStatus(.onYourPhone)
            case .speaking: return PokiStatus(.speaking, word: talk.word)
            // Interrupted says so for a moment, and Synapse is listening again already.
            case .listening, .hearing, .interrupted: return PokiStatus(.listening, word: talk.word)
            }
        }
        if !model.approvals.isEmpty { return PokiStatus(.needsYou) }
        if model.handoffText != nil { return PokiStatus(.yourTurn) }
        if chat.running { return PokiStatus(running(chat.entries)) }
        // An outside agent has the phone (its own MCP session, or a task it handed to Synapse).
        if model.currentCaller != nil { return PokiStatus(.onYourPhone) }
        if SetupIssueHint.runnerIssue(model: model) != nil { return PokiStatus(.cantReach) }
        if chat.canRetry { return PokiStatus(.tripped) }
        if DoneLinger.shared.showing { return PokiStatus(.done) }
        // Setup is open, unless only the loopback is missing and Synapse can start without it (main's rule for Home).
        if !model.canStartTasks { return PokiStatus(.hello) }
        if !(model.sessionOn || model.wantsOn) { return PokiStatus(.paused, word: StatusWord.off.text) }
        // Standing by (after Turn On, after the idle minute, or after the owner's pause) is Ready: the
        // next task or agent request wakes it, and nothing is yours to do (the owner, 2026-11-13).
        return PokiStatus(.ready)
    }

    /// During a task: thinking until its first step shows, checking while the model weighs a sensitive
    /// step, on the phone for the rest. Not from `awaitingModel`, which flips at every step.
    private static func running(_ entries: [ChatEntry]) -> PokiMood {
        var acted = false
        for entry in entries.reversed() {
            switch entry.kind {
            case .you, .request: return acted ? .onYourPhone : .thinking
            case .note(.modelChecking): if !acted { return .checking }
            case .note(.approval(let note)): if !acted, note.state == .asking, note.byModel { return .checking }
            case .plan, .step: acted = true
            default: continue
            }
        }
        return acted ? .onYourPhone : .thinking
    }

    /// The sample conversations (`-pokiChat`), for screenshots: the state their scene shows.
    private static func sample() -> PokiStatus? {
        guard let scene = UserDefaults.standard.string(forKey: "pokiChat") else { return nil }
        switch scene {
        case "empty", "rested": return PokiStatus(.ready)
        case "working": return PokiStatus(.onYourPhone)
        case "approval": return PokiStatus(.needsYou)
        case "handoff": return PokiStatus(.yourTurn)
        case "failed", "setupHint": return PokiStatus(.tripped)
        case "paused": return PokiStatus(.paused)
        default: return PokiStatus(.done)
        }
    }
}

/// A task that ended well keeps the mark green for a moment (4.5 s), then Synapse is ready again.
@MainActor
@Observable
final class DoneLinger {
    static let shared = DoneLinger()
    private(set) var showing = false
    private var task: Task<Void, Never>?

    func celebrate() {
        showing = true
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(4.5))
            if !Task.isCancelled { showing = false }
        }
    }
}

/// Synapse as an avatar: the mark for its state on the dark tile, with an app icon's corner and a
/// hairline in the state's colour.
struct PokiAvatar: View {
    var size: CGFloat
    var mood: PokiMood = .ready

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
        SynapseBadge(look: mood.look)
            .frame(width: size, height: size)
            .clipShape(shape)
            .overlay(shape.strokeBorder(mood.look.tone.opacity(0.4), lineWidth: 1))
    }
}

/// A dot and the status word: "● Ready".
struct PokiStatusLine: View {
    var status: PokiStatus
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(status.mood.dot).frame(width: 6, height: 6)
            Text(verbatim: status.word).lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}
