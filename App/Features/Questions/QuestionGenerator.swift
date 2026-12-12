import FaithModels
import FoundationModels
import OSLog
import PracticeGate

/// Asks Apple's on-device model for today's two questions, from BSB text only.
/// Any problem (model unavailable, refusal, guardrail, bad output) falls back to cloze,
/// so an AI problem never blocks the practice. Never logs question or passage text.
@MainActor
enum QuestionGenerator {
    private static let log = Logger(subsystem: "com.charliesay.faith", category: "questions")

    private static let instructions = """
        You write two multiple-choice questions that help a reader recall a Bible passage they have \
        just read. Ask only about facts stated plainly in the passage: who, what, where, when, and what \
        was said or done. Do not ask about meaning, application or feelings. Each question has four \
        short choices and exactly one correct choice, taken from the passage's own words. The other \
        three choices must be clearly wrong according to the passage. Never quote or invent Scripture \
        that is not in the passage. Never write as if you were speaking for God.
        """

    /// Today's questions: generated when the model gives good output, otherwise cloze.
    static func questions(for bsb: Passage, day: PracticeDay) async -> [Question] {
        let excerpt = QuestionSource.modelExcerpt(of: bsb, day: day)
        let candidates = await generate(from: excerpt)
        return QuestionSource.questions(generated: candidates, excerpt: excerpt, fullPassage: bsb, day: day)
    }

    /// Raw model output, or nil when the model can't or won't answer.
    private static func generate(from excerpt: Passage) async -> [QuestionCandidate]? {
        // Belt and braces: QuestionSource already empties non-BSB passages.
        guard excerpt.translation == .bsb, !excerpt.verses.isEmpty else { return nil }
        let model = SystemLanguageModel.default
        guard case .available = model.availability else {
            log.notice("Model unavailable; using fill-in-the-blank questions")
            return nil
        }
        do {
            let session = LanguageModelSession(model: model, instructions: instructions)
            let response = try await session.respond(
                to: prompt(for: excerpt),
                generating: GeneratedQuiz.self,
                options: GenerationOptions(samplingMode: .greedy),
                contextOptions: ContextOptions(includeSchemaInPrompt: true)
            )
            return response.content.questions.map(\.candidate)
        } catch {
            // Type name only: error descriptions may echo the prompt.
            log.notice("Generation failed (\(String(describing: type(of: error)), privacy: .public)); using fill-in-the-blank questions")
            return nil
        }
    }

    private static func prompt(for excerpt: Passage) -> String {
        let verses = excerpt.verses.map { "\($0.number) \($0.text)" }.joined(separator: "\n")
        return "Passage: \(excerpt.reference) (Berean Standard Bible)\n\n\(verses)"
    }
}

@Generable(description: "Two multiple-choice recall questions about a Bible passage")
struct GeneratedQuiz {
    @Guide(description: "Exactly two questions about different facts in the passage", .count(2))
    let questions: [GeneratedQuestion]
}

@Generable(description: "A multiple-choice question about a fact stated in the passage")
struct GeneratedQuestion {
    @Guide(description: "A short question about something the passage plainly says")
    let prompt: String

    @Guide(description: "Four short answer choices. Exactly one is correct according to the passage.", .count(4))
    let choices: [String]

    @Guide(description: "The position of the correct choice, from 0 to 3", .range(0...3))
    let correctIndex: Int

    @Guide(description: "The verse number where the passage states the answer")
    let verseNumber: Int

    var candidate: QuestionCandidate {
        QuestionCandidate(prompt: prompt, choices: choices, correctIndex: correctIndex, verseNumber: verseNumber)
    }
}
