import FaithModels

// Practice Gate: pure rules that decide whether today's practice passes.
// No UI, no storage, no Apple ML frameworks. The app injects anything device-specific.

/// The outcome of one step's check.
public enum StepVerdict: Hashable, Sendable {
    case passed
    /// A calm, plain reason Charlie can act on.
    case failed(String)

    public var passed: Bool { self == .passed }

    public var reason: String? {
        if case .failed(let reason) = self { return reason }
        return nil
    }
}

/// The steps the gate judges. Reading is recorded by the reading step itself.
public enum PracticeStep: String, Hashable, Sendable, CaseIterable {
    case prayer
    case questions
    case response
}

/// Everything the gate needs for a whole-practice verdict.
public struct PracticeInput: Sendable {
    public let prayerElapsedSeconds: Int
    public let questions: [Question]
    /// Chosen choice index keyed by question id.
    public let answers: [String: Int]
    public let response: String
    public let responseContext: ResponseContext

    public init(
        prayerElapsedSeconds: Int,
        questions: [Question],
        answers: [String: Int],
        response: String,
        responseContext: ResponseContext
    ) {
        self.prayerElapsedSeconds = prayerElapsedSeconds
        self.questions = questions
        self.answers = answers
        self.response = response
        self.responseContext = responseContext
    }
}

public struct PracticeVerdict: Hashable, Sendable {
    public let prayer: StepVerdict
    public let questions: StepVerdict
    public let response: StepVerdict

    public var isComplete: Bool { prayer.passed && questions.passed && response.passed }

    /// One reason per failed step.
    public var failureReasons: [PracticeStep: String] {
        let pairs: [(PracticeStep, StepVerdict)] = [(.prayer, prayer), (.questions, questions), (.response, response)]
        return Dictionary(uniqueKeysWithValues: pairs.compactMap { step, verdict in
            verdict.reason.map { (step, $0) }
        })
    }
}

public enum PracticeCheck {
    /// Judges every step at once. Each failed step carries its own reason.
    public static func evaluate(
        _ input: PracticeInput,
        rules: ResponseRules = .standard,
        semanticSimilarity: SemanticSimilarity? = nil
    ) -> PracticeVerdict {
        PracticeVerdict(
            prayer: PrayerCheck.verdict(elapsedSeconds: input.prayerElapsedSeconds),
            questions: AnswerCheck.verdict(questions: input.questions, answers: input.answers),
            response: ResponseCheck.verdict(
                input.response,
                context: input.responseContext,
                rules: rules,
                semanticSimilarity: semanticSimilarity
            )
        )
    }
}

/// Prayer passes on elapsed time alone. Voiced seconds are evidence, never a gate (D10).
public enum PrayerCheck {
    public static let minimumSeconds = 5 * 60

    public static func verdict(elapsedSeconds: Int) -> StepVerdict {
        guard elapsedSeconds < minimumSeconds else { return .passed }
        return .failed("Keep praying: \(clock(max(elapsedSeconds, 0))) of \(clock(minimumSeconds)) so far.")
    }

    static func clock(_ seconds: Int) -> String {
        "\(seconds / 60):" + (seconds % 60 < 10 ? "0" : "") + "\(seconds % 60)"
    }
}

/// Questions pass when every answer is correct. Retrying is always allowed: the check is stateless.
public enum AnswerCheck {
    public static func isCorrect(_ question: Question, choice: Int?) -> Bool {
        guard let choice, question.choices.indices.contains(choice) else { return false }
        return choice == question.correctIndex
    }

    public static func verdict(questions: [Question], answers: [String: Int]) -> StepVerdict {
        guard !questions.isEmpty else { return .failed("Today's questions aren't ready yet.") }
        let unanswered = questions.filter { answers[$0.id] == nil }
        guard unanswered.isEmpty else {
            return .failed(questions.count == 2 ? "Answer both questions." : "Answer every question.")
        }
        let wrong = questions.filter { !isCorrect($0, choice: answers[$0.id]) }.count
        guard wrong > 0 else { return .passed }
        let noun = wrong == 1 ? "answer isn't" : "answers aren't"
        return .failed("\(wrong) \(noun) right yet. Have another look at the passage.")
    }
}
