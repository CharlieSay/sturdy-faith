import FaithModels
import Foundation

/// A multiple-choice question as the on-device model wrote it, before any checking.
public struct QuestionCandidate: Hashable, Sendable {
    public let prompt: String
    public let choices: [String]
    public let correctIndex: Int
    public let verseNumber: Int?

    public init(prompt: String, choices: [String], correctIndex: Int, verseNumber: Int?) {
        self.prompt = prompt
        self.choices = choices
        self.correctIndex = correctIndex
        self.verseNumber = verseNumber
    }
}

/// The pure half of the question source: what text the model may see, whether its output
/// is good enough, and the cloze fallback. The model call itself lives in the app.
public enum QuestionSource {
    public static let questionCount = 2
    public static let choiceCount = 4
    /// About 1,200 tokens of BSB, leaving room in the 4,096-token window for instructions and output.
    public static let defaultMaxWords = 900
    static let maxPromptLength = 300
    static let maxChoiceLength = 120
    /// Share of the correct answer's content words that must appear in the passage.
    static let answerSupportRatio = 0.75

    /// The questions to store for today: the model's when they pass validation, otherwise cloze.
    /// `excerpt` is what the model saw; `fullPassage` is today's BSB passage for the fallback.
    public static func questions(
        generated candidates: [QuestionCandidate]?,
        excerpt: Passage,
        fullPassage: Passage,
        day: PracticeDay
    ) -> [Question] {
        if let candidates, let valid = validated(candidates, passage: excerpt, day: day) {
            return valid
        }
        return ClozeBuilder.questions(from: fullPassage, day: day, count: questionCount)
    }

    /// Model output turned into questions, or nil if anything about it is off.
    public static func validated(_ candidates: [QuestionCandidate], passage: Passage, day: PracticeDay) -> [Question]? {
        guard passage.translation == .bsb, candidates.count == questionCount else { return nil }
        let prompts = candidates.map { TextTools.normalised($0.prompt) }
        guard Set(prompts).count == prompts.count else { return nil }
        let passageStems = Set(TextTools.keys(in: passage.plainText).map(TextTools.stem))
        let verseNumbers = Set(passage.verses.map(\.number))
        var questions: [Question] = []
        for (offset, candidate) in candidates.enumerated() {
            guard isWellFormed(candidate), isSupported(candidate, by: passageStems) else { return nil }
            questions.append(Question(
                id: "\(day.id)-generated-\(offset + 1)",
                prompt: trimmed(candidate.prompt),
                choices: candidate.choices.map(trimmed),
                correctIndex: candidate.correctIndex,
                source: .generated,
                verseNumber: candidate.verseNumber.flatMap { verseNumbers.contains($0) ? $0 : nil }
            ))
        }
        return questions
    }

    /// The BSB text to give the model: the whole passage if it fits, otherwise a run of
    /// consecutive verses chosen by the practice day. Returns an empty passage for anything
    /// that is not BSB, so NIV text can never reach a model.
    public static func modelExcerpt(of passage: Passage, day: PracticeDay, maxWords: Int = defaultMaxWords) -> Passage {
        guard passage.translation == .bsb else {
            return Passage(reference: passage.reference, translation: passage.translation, verses: [])
        }
        let counts = passage.verses.map { TextTools.words(in: $0.text).count }
        guard counts.reduce(0, +) > maxWords else { return passage }
        let windows = passage.verses.indices.map { window(from: $0, counts: counts, maxWords: maxWords) }
        let full = windows.filter { range in range.reduce(0) { $0 + counts[$1] } * 2 >= maxWords }
        var generator = SeededGenerator(day: day, reference: passage.reference, purpose: "excerpt")
        let chosen = full.isEmpty ? windows[0] : full[generator.next(below: full.count)]
        return Passage(reference: passage.reference, translation: .bsb, verses: Array(passage.verses[chosen]))
    }

    /// Consecutive verses from `start` that fit in `maxWords`. Always at least one verse.
    private static func window(from start: Int, counts: [Int], maxWords: Int) -> Range<Int> {
        var end = start + 1
        var total = counts[start]
        while end < counts.count, total + counts[end] <= maxWords {
            total += counts[end]
            end += 1
        }
        return start..<end
    }

    private static func isWellFormed(_ candidate: QuestionCandidate) -> Bool {
        let prompt = trimmed(candidate.prompt)
        let choices = candidate.choices.map(trimmed)
        return !prompt.isEmpty
            && prompt.count <= maxPromptLength
            && choices.count == choiceCount
            && choices.allSatisfy { !$0.isEmpty && $0.count <= maxChoiceLength }
            && Set(choices.map(TextTools.normalised)).count == choiceCount
            && choices.indices.contains(candidate.correctIndex)
    }

    /// The correct answer's content words must mostly appear in the passage itself.
    private static func isSupported(_ candidate: QuestionCandidate, by passageStems: Set<String>) -> Bool {
        let answer = candidate.choices[candidate.correctIndex]
        let content = TextTools.keys(in: answer).filter { !Stopwords.english.contains($0) }.map(TextTools.stem)
        guard !content.isEmpty else { return false }
        let found = content.filter(passageStems.contains).count
        return Double(found) / Double(content.count) >= answerSupportRatio
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
