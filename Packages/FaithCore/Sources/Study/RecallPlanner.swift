import Foundation

/// One question as the on-device model returned it. `noteNumber` is 1-based into the notes
/// that were put in the prompt (`RecallPrompt.modelNotes`).
public struct GeneratedRecall: Hashable, Sendable {
    public let noteNumber: Int
    public let question: String

    public init(noteNumber: Int, question: String) {
        self.noteNumber = noteNumber
        self.question = question
    }
}

/// Chooses the recall questions for the start of a study session.
/// Model output is checked here; anything wrong falls back to re-asking a past main claim.
public enum RecallPlanner {
    public static let questionCount = 2
    /// Below this many notes the model isn't asked; the fallback is used instead.
    public static let minimumNotesForModel = 2
    public static let maxQuestionLength = 200
    /// Note text at least this long that appears inside a question gives the answer away.
    static let giveawayLength = 12

    public static func shouldTryModel(notes: [StudyNote], modelAvailable: Bool) -> Bool {
        modelAvailable && RecallPrompt.modelNotes(from: notes).count >= minimumNotesForModel
    }

    /// The questions to ask: good model output if there is some, otherwise the fallback.
    /// No usable notes means no questions, and the session starts normally.
    public static func plan(notes: [StudyNote], generated: [GeneratedRecall]?, rotation: Int) -> [RecallQuestion] {
        if let generated, let checked = validate(generated, against: RecallPrompt.modelNotes(from: notes)) {
            return checked
        }
        return fallback(from: notes, rotation: rotation)
    }

    /// Checks model output against the notes it was given. Nil means "bad output".
    public static func validate(_ items: [GeneratedRecall], against notes: [StudyNote]) -> [RecallQuestion]? {
        guard items.count == questionCount else { return nil }
        var seen = Set<String>()
        var questions: [RecallQuestion] = []
        for item in items {
            let prompt = item.question.trimmingCharacters(in: .whitespacesAndNewlines)
            guard
                notes.indices.contains(item.noteNumber - 1),
                !prompt.isEmpty,
                prompt.count <= maxQuestionLength,
                seen.insert(prompt.lowercased()).inserted
            else { return nil }
            let note = notes[item.noteNumber - 1]
            guard !givesAnswerAway(prompt, note: note) else { return nil }
            questions.append(RecallQuestion(prompt: prompt, note: note, source: .generated))
        }
        return questions
    }

    /// "What was the main claim of lesson N?" for past lessons, oldest first,
    /// starting at `rotation` so successive sessions ask about different lessons.
    public static func fallback(from notes: [StudyNote], rotation: Int, count: Int = questionCount) -> [RecallQuestion] {
        let eligible = latestNotePerLesson(notes)
        guard !eligible.isEmpty else { return [] }
        let start = ((rotation % eligible.count) + eligible.count) % eligible.count
        return (0..<min(count, eligible.count)).compactMap { offset in
            let note = eligible[(start + offset) % eligible.count]
            guard let lesson = note.lessonNumber else { return nil }
            return RecallQuestion(prompt: "What was the main claim of lesson \(lesson)?", note: note, source: .mainClaim)
        }
    }

    private static func latestNotePerLesson(_ notes: [StudyNote]) -> [StudyNote] {
        let withClaims = notes.filter { $0.lessonNumber != nil && !$0.trimmedMainClaim.isEmpty }
        let latest = Dictionary(grouping: withClaims, by: { $0.lessonNumber ?? 0 })
            .compactMap { $0.value.max { $0.writtenAt < $1.writtenAt } }
        return latest.sorted {
            ($0.writtenAt, $0.lessonNumber ?? 0) < ($1.writtenAt, $1.lessonNumber ?? 0)
        }
    }

    private static func givesAnswerAway(_ prompt: String, note: StudyNote) -> Bool {
        let question = prompt.lowercased()
        return note.fields.contains { field in
            field.text.count >= giveawayLength && question.contains(field.text.lowercased())
        }
    }
}
