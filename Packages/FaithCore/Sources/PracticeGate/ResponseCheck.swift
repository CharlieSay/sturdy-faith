import FaithModels
import Foundation

/// An accepted response from an earlier practice day.
public struct PastResponse: Hashable, Sendable {
    public let day: PracticeDay
    public let text: String

    public init(day: PracticeDay, text: String) {
        self.day = day
        self.text = text
    }
}

/// What the response is checked against.
public struct ResponseContext: Hashable, Sendable {
    public let today: PracticeDay
    /// Today's passage in the BSB.
    public let bsb: Passage
    /// Today's NIV UK text when cached. Used for plain word matching only.
    public let niv: Passage?
    /// Accepted responses from earlier days. Anything outside the look-back window is ignored.
    public let recent: [PastResponse]

    public init(today: PracticeDay, bsb: Passage, niv: Passage?, recent: [PastResponse]) {
        self.today = today
        self.bsb = bsb
        self.niv = niv
        self.recent = recent
    }

    public var reference: PassageReference { bsb.reference }
}

/// Similarity of two of Charlie's responses, 0 (unrelated) to 1 (same meaning). Nil when unknown.
/// The app supplies one backed by NaturalLanguage sentence embeddings; the gate never imports it.
public typealias SemanticSimilarity = (String, String) -> Double?

/// Thresholds for the response check.
///
/// - 4 words and 20 characters: a real line ("Born again by the Spirit") clears it easily,
///   "foobar", "ok", "amen" and a bare "John 3" do not.
/// - 14 days back: the spec's window. A response from 15 or more days ago may be reused.
/// - Edit similarity 0.8: a 50-character line can change about 10 characters (a word swapped,
///   one added) and still count as a repeat. Lines that share only a phrase score well below it.
/// - Semantic similarity 0.92: deliberately high, because every response is about faith and
///   embeddings of different devotional lines sit close together. Tune on the phone.
public struct ResponseRules: Hashable, Sendable {
    public let minimumWords: Int
    public let minimumCharacters: Int
    public let lookbackDays: Int
    public let editSimilarityThreshold: Double
    public let semanticSimilarityThreshold: Double

    public init(
        minimumWords: Int,
        minimumCharacters: Int,
        lookbackDays: Int,
        editSimilarityThreshold: Double,
        semanticSimilarityThreshold: Double
    ) {
        self.minimumWords = minimumWords
        self.minimumCharacters = minimumCharacters
        self.lookbackDays = lookbackDays
        self.editSimilarityThreshold = editSimilarityThreshold
        self.semanticSimilarityThreshold = semanticSimilarityThreshold
    }

    public static let standard = ResponseRules(
        minimumWords: 4,
        minimumCharacters: 20,
        lookbackDays: 14,
        editSimilarityThreshold: 0.8,
        semanticSimilarityThreshold: 0.92
    )
}

public enum ResponseProblem: Hashable, Sendable {
    case empty
    case tooShort
    case notAboutPassage
    /// Close to the response accepted on this day.
    case tooSimilar(to: PracticeDay)

    public func message(for reference: PassageReference, rules: ResponseRules = .standard) -> String {
        switch self {
        case .empty:
            "Write one line about \(reference)."
        case .tooShort:
            "Write a little more: at least \(rules.minimumWords) words."
        case .notAboutPassage:
            "Mention something from \(reference)."
        case .tooSimilar:
            "This is close to a recent response. Say something new from \(reference)."
        }
    }
}

public enum ResponseCheck {
    public static func verdict(
        _ text: String,
        context: ResponseContext,
        rules: ResponseRules = .standard,
        semanticSimilarity: SemanticSimilarity? = nil
    ) -> StepVerdict {
        guard let problem = problem(text, context: context, rules: rules, semanticSimilarity: semanticSimilarity) else {
            return .passed
        }
        return .failed(problem.message(for: context.reference, rules: rules))
    }

    /// The first rule the response breaks, or nil when it passes.
    public static func problem(
        _ text: String,
        context: ResponseContext,
        rules: ResponseRules = .standard,
        semanticSimilarity: SemanticSimilarity? = nil
    ) -> ResponseProblem? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        guard TextTools.words(in: trimmed).count >= rules.minimumWords, trimmed.count >= rules.minimumCharacters else {
            return .tooShort
        }
        guard refersToPassage(trimmed, context: context) else { return .notAboutPassage }
        if let day = nearDuplicateDay(trimmed, context: context, rules: rules, semanticSimilarity: semanticSimilarity) {
            return .tooSimilar(to: day)
        }
        return nil
    }

    static func refersToPassage(_ text: String, context: ResponseContext) -> Bool {
        if ReferenceMatcher.names(context.reference, in: text) { return true }
        let passages = [context.bsb] + (context.niv.map { [$0] } ?? [])
        let passageStems = Set(passages.flatMap { distinctiveStems(in: $0.plainText) })
        return !passageStems.isDisjoint(with: distinctiveStems(in: text))
    }

    static func distinctiveStems(in text: String) -> [String] {
        TextTools.keys(in: text).filter(TextTools.isDistinctive).map(TextTools.stem)
    }

    /// The most recent day in the window whose response is too close, if any.
    private static func nearDuplicateDay(
        _ text: String,
        context: ResponseContext,
        rules: ResponseRules,
        semanticSimilarity: SemanticSimilarity?
    ) -> PracticeDay? {
        let window = context.recent
            .filter { (1...rules.lookbackDays).contains(daysBetween($0.day, and: context.today)) }
            .sorted { $0.day > $1.day }
        return window.first { past in
            if TextTools.editSimilarity(text, past.text) >= rules.editSimilarityThreshold { return true }
            guard let score = semanticSimilarity?(text, past.text) else { return false }
            return score >= rules.semanticSimilarityThreshold
        }?.day
    }

    /// Whole days from `earlier` to `later` by calendar date. Time zones do not matter for dates.
    static func daysBetween(_ earlier: PracticeDay, and later: PracticeDay) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let start = DateComponents(year: earlier.year, month: earlier.month, day: earlier.day)
        let end = DateComponents(year: later.year, month: later.month, day: later.day)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}
