import Foundation

/// Builds the on-device model's input from Charlie's own notes only.
/// No TheosU content exists in the app, so none can reach the model.
/// The text built here is private: never log it.
public enum RecallPrompt {
    /// Most recent notes given to the model. Keeps the prompt well inside the 4,096-token window.
    public static let noteLimit = 6
    /// Characters kept from each answer.
    public static let fieldLimit = 280

    public static let instructions = """
        You help a Christian recall his own Bible study notes. \
        Write exactly two short questions that ask him to remember what he wrote. \
        Each question must be about one numbered note and must not contain the answer. \
        Ask about ideas, not wording. Do not add teaching or commentary.
        """

    /// The notes to show the model, oldest first, numbered 1... in the prompt.
    public static func modelNotes(from notes: [StudyNote]) -> [StudyNote] {
        let withContent = notes.filter(\.hasContent).sorted { $0.writtenAt < $1.writtenAt }
        return Array(withContent.suffix(noteLimit))
    }

    public static func text(for notes: [StudyNote]) -> String {
        let blocks = notes.enumerated().map { index, note in
            let heading = note.lessonNumber.map { "Note \(index + 1) (lesson \($0))" } ?? "Note \(index + 1)"
            let lines = note.fields.map { "\($0.label): \(String($0.text.prefix(fieldLimit)))" }
            return ([heading] + lines).joined(separator: "\n")
        }
        return "My notes:\n\n" + blocks.joined(separator: "\n\n")
            + "\n\nWrite two recall questions, each naming the note number it is about."
    }
}
