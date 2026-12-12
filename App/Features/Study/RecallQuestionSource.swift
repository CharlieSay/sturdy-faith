import FoundationModels
import Study

/// Writes recall questions from Charlie's own past notes with the on-device model.
/// Only his notes go in; there is no TheosU content in the app. Nothing here is logged.
/// Any failure (unavailable, refusal, guardrail, bad output) falls back to re-asking a past main claim.
enum RecallQuestionSource {
    static func questions(notes: [StudyNote], rotation: Int) async -> [RecallQuestion] {
        let available = SystemLanguageModel.default.isAvailable
        guard RecallPlanner.shouldTryModel(notes: notes, modelAvailable: available) else {
            return RecallPlanner.plan(notes: notes, generated: nil, rotation: rotation)
        }
        let generated = await generate(from: RecallPrompt.modelNotes(from: notes))
        return RecallPlanner.plan(notes: notes, generated: generated, rotation: rotation)
    }

    private static func generate(from notes: [StudyNote]) async -> [GeneratedRecall]? {
        let session = LanguageModelSession(instructions: RecallPrompt.instructions)
        do {
            let response = try await session.respond(
                to: RecallPrompt.text(for: notes),
                generating: RecallDraft.self,
                includeSchemaInPrompt: true
            )
            return response.content.questions.map {
                GeneratedRecall(noteNumber: $0.noteNumber, question: $0.question)
            }
        } catch {
            // Deliberately silent: the error may describe the prompt, which is private.
            return nil
        }
    }
}

@Generable
struct RecallDraft {
    @Guide(description: "Exactly two recall questions.", .count(2))
    var questions: [RecallDraftQuestion]
}

@Generable
struct RecallDraftQuestion {
    @Guide(description: "The number of the note this question is about.")
    var noteNumber: Int

    @Guide(description: "A short question asking him to recall what he wrote. It must not contain the answer.")
    var question: String
}
