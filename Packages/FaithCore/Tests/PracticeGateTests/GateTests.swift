import FaithModels
import Testing
@testable import PracticeGate

@Suite("Prayer step")
struct PrayerCheckTests {
    @Test(arguments: [
        (0, false),
        (299, false),  // 4:59
        (300, true),   // 5:00
        (1_200, true),
    ])
    func prayer(elapsedSeconds: Int, passes: Bool) {
        #expect(PrayerCheck.verdict(elapsedSeconds: elapsedSeconds).passed == passes)
    }

    @Test("Failure says how far along the prayer is")
    func reason() {
        #expect(PrayerCheck.verdict(elapsedSeconds: 299) == .failed("Keep praying: 4:59 of 5:00 so far."))
    }
}

@Suite("Question answers")
struct AnswerCheckTests {
    static let questions = ClozeBuilder.questions(from: Fixtures.bsb, day: Fixtures.today)

    static func answers(correct: Bool) -> [String: Int] {
        Dictionary(uniqueKeysWithValues: questions.map { question in
            let choice = correct ? question.correctIndex : (question.correctIndex + 1) % question.choices.count
            return (question.id, choice)
        })
    }

    @Test("Wrong then right answers: the retry passes")
    func wrongThenRight() {
        let wrong = AnswerCheck.verdict(questions: Self.questions, answers: Self.answers(correct: false))
        let right = AnswerCheck.verdict(questions: Self.questions, answers: Self.answers(correct: true))
        #expect(!wrong.passed)
        #expect(wrong.reason?.contains("Have another look") == true)
        #expect(right == .passed)
    }

    @Test("One wrong answer still fails")
    func oneWrong() {
        var answers = Self.answers(correct: true)
        let first = Self.questions[0]
        answers[first.id] = (first.correctIndex + 1) % first.choices.count
        #expect(AnswerCheck.verdict(questions: Self.questions, answers: answers) == .failed("1 answer isn't right yet. Have another look at the passage."))
    }

    @Test("Unanswered questions fail")
    func unanswered() {
        #expect(AnswerCheck.verdict(questions: Self.questions, answers: [:]) == .failed("Answer both questions."))
    }

    @Test("No questions cannot pass")
    func noQuestions() {
        #expect(!AnswerCheck.verdict(questions: [], answers: [:]).passed)
    }

    @Test("An out-of-range choice is wrong, not a crash")
    func outOfRange() {
        let question = Self.questions[0]
        #expect(!AnswerCheck.isCorrect(question, choice: 99))
        #expect(!AnswerCheck.isCorrect(question, choice: nil))
        #expect(AnswerCheck.isCorrect(question, choice: question.correctIndex))
    }
}

@Suite("Whole practice verdict")
struct PracticeVerdictTests {
    static func input(prayer: Int, correct: Bool, response: String) -> PracticeInput {
        PracticeInput(
            prayerElapsedSeconds: prayer,
            questions: AnswerCheckTests.questions,
            answers: AnswerCheckTests.answers(correct: correct),
            response: response,
            responseContext: Fixtures.context()
        )
    }

    @Test("Everything passing completes the practice")
    func complete() {
        let verdict = PracticeCheck.evaluate(Self.input(prayer: 300, correct: true, response: "I need the Spirit to make me new"))
        #expect(verdict.isComplete)
        #expect(verdict.failureReasons.isEmpty)
    }

    @Test("Each failed step carries its own reason")
    func failures() {
        let verdict = PracticeCheck.evaluate(Self.input(prayer: 299, correct: false, response: "foobar"))
        #expect(!verdict.isComplete)
        #expect(Set(verdict.failureReasons.keys) == [.prayer, .questions, .response])
        #expect(verdict.failureReasons[.response] == "Write a little more: at least 4 words.")
    }
}
