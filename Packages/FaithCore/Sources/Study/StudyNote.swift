import Foundation

/// Charlie's own written answers after a study session. Private content:
/// never log it or put it in a notification. Descriptions are redacted for that reason.
public struct StudyNote: Hashable, Sendable, Identifiable {
    public let id: String
    public let lessonNumber: Int?
    public let writtenAt: Date
    public let mainClaim: String
    public let supportingScripture: String
    public let stillQuestion: String
    public let willApply: String

    public init(
        id: String,
        lessonNumber: Int?,
        writtenAt: Date,
        mainClaim: String,
        supportingScripture: String,
        stillQuestion: String,
        willApply: String
    ) {
        self.id = id
        self.lessonNumber = lessonNumber
        self.writtenAt = writtenAt
        self.mainClaim = mainClaim
        self.supportingScripture = supportingScripture
        self.stillQuestion = stillQuestion
        self.willApply = willApply
    }

    /// The four prompts in order, labelled, trimmed, with empty answers left out.
    public var fields: [RecallReveal] {
        [
            RecallReveal(label: "Main claim", text: mainClaim),
            RecallReveal(label: "Supporting Scripture", text: supportingScripture),
            RecallReveal(label: "What I still question", text: stillQuestion),
            RecallReveal(label: "What I'll apply", text: willApply),
        ]
        .map { RecallReveal(label: $0.label, text: $0.text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        .filter { !$0.text.isEmpty }
    }

    public var hasContent: Bool { !fields.isEmpty }

    var trimmedMainClaim: String { mainClaim.trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension StudyNote: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String { "StudyNote(lesson: \(lessonNumber.map(String.init) ?? "-"))" }
    public var debugDescription: String { description }
}

/// One labelled part of a past note, shown after Charlie answers a recall question.
public struct RecallReveal: Hashable, Sendable {
    public let label: String
    public let text: String

    public init(label: String, text: String) {
        self.label = label
        self.text = text
    }
}

/// A question asked at the start of a study session, drawn from one of Charlie's past notes.
public struct RecallQuestion: Hashable, Sendable, Identifiable {
    public enum Source: String, Hashable, Sendable {
        /// Written by the on-device model from his notes.
        case generated
        /// Deterministic: "What was the main claim of lesson N?"
        case mainClaim
    }

    public let id: String
    public let prompt: String
    public let note: StudyNote
    public let source: Source

    public init(prompt: String, note: StudyNote, source: Source) {
        // In memory only (SwiftUI identity). Never logged.
        self.id = "\(source.rawValue)-\(note.id)-\(prompt)"
        self.prompt = prompt
        self.note = note
        self.source = source
    }

    /// What to show once he has answered: his main claim for the fallback, the whole note otherwise.
    public var reveal: [RecallReveal] {
        switch source {
        case .mainClaim: note.fields.filter { $0.label == "Main claim" }
        case .generated: note.fields
        }
    }
}

extension RecallQuestion: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String { "RecallQuestion(\(source.rawValue), \(note))" }
    public var debugDescription: String { description }
}
