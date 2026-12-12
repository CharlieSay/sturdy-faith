import Foundation

/// A multiple-choice question on today's passage. Built from the BSB only.
public struct Question: Hashable, Sendable, Codable, Identifiable {
    public enum Source: String, Hashable, Sendable, Codable {
        /// Deterministic fill-in-the-blank. No AI.
        case cloze
        /// Written by the on-device model from BSB text. Shown labelled as generated.
        case generated
    }

    public let id: String
    public let prompt: String
    public let choices: [String]
    public let correctIndex: Int
    public let source: Source
    /// The BSB verse the question is drawn from, when known.
    public let verseNumber: Int?

    public init(id: String, prompt: String, choices: [String], correctIndex: Int, source: Source, verseNumber: Int?) {
        precondition(choices.indices.contains(correctIndex), "correctIndex out of range")
        self.id = id
        self.prompt = prompt
        self.choices = choices
        self.correctIndex = correctIndex
        self.source = source
        self.verseNumber = verseNumber
    }
}
