import FaithModels
import Testing
@testable import PracticeGate

@Suite("Question source: validation and fallback")
struct QuestionSourceTests {
    static let good = [
        QuestionCandidate(
            prompt: "Who came to Jesus at night?",
            choices: ["Nicodemus", "Peter", "John the Baptist", "Pilate"],
            correctIndex: 0,
            verseNumber: 2
        ),
        QuestionCandidate(
            prompt: "What must a person be born of to enter the kingdom of God?",
            choices: ["Fire and wind", "Water and the Spirit", "Gold and silver", "Bread and wine"],
            correctIndex: 1,
            verseNumber: 5
        ),
    ]

    static func replacing(_ index: Int, with candidate: QuestionCandidate) -> [QuestionCandidate] {
        good.enumerated().map { $0.offset == index ? candidate : $0.element }
    }

    static let badOutputs: [(String, [QuestionCandidate]?)] = [
        ("model unavailable or refused", nil),
        ("no questions", []),
        ("one question", Array(good.prefix(1))),
        ("three questions", good + good.prefix(1)),
        ("three choices", replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", "Peter", "Pilate"], correctIndex: 0, verseNumber: 2))),
        ("duplicate choices", replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", "nicodemus ", "Peter", "Pilate"], correctIndex: 0, verseNumber: 2))),
        ("blank choice", replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", " ", "Peter", "Pilate"], correctIndex: 0, verseNumber: 2))),
        ("index out of range", replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", "Peter", "John", "Pilate"], correctIndex: 4, verseNumber: 2))),
        ("negative index", replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", "Peter", "John", "Pilate"], correctIndex: -1, verseNumber: 2))),
        ("empty prompt", replacing(0, with: QuestionCandidate(prompt: "  ", choices: ["Nicodemus", "Peter", "John", "Pilate"], correctIndex: 0, verseNumber: 2))),
        ("answer not in the passage", replacing(1, with: QuestionCandidate(prompt: "Where did Nicodemus live?", choices: ["Jerusalem", "Capernaum", "Bethany", "Rome"], correctIndex: 0, verseNumber: nil))),
        ("same question twice", [good[0], good[0]]),
    ]

    @Test("Good output is used and labelled as generated")
    func goodOutput() throws {
        let questions = QuestionSource.questions(generated: Self.good, excerpt: Fixtures.bsb, fullPassage: Fixtures.bsb, day: Fixtures.today)
        #expect(questions.count == 2)
        #expect(questions.allSatisfy { $0.source == .generated })
        #expect(questions.map(\.id) == ["2026-12-10-generated-1", "2026-12-10-generated-2"])
        #expect(questions[1].choices[questions[1].correctIndex] == "Water and the Spirit")
    }

    @Test("Bad output falls back to the cloze questions", arguments: badOutputs)
    func fallback(name: String, candidates: [QuestionCandidate]?) {
        let questions = QuestionSource.questions(generated: candidates, excerpt: Fixtures.bsb, fullPassage: Fixtures.bsb, day: Fixtures.today)
        #expect(questions == ClozeBuilder.questions(from: Fixtures.bsb, day: Fixtures.today), "\(name)")
    }

    @Test("A verse number outside the passage is dropped, not trusted")
    func unknownVerse() throws {
        let candidates = Self.replacing(0, with: QuestionCandidate(prompt: "Who came to Jesus at night?", choices: ["Nicodemus", "Peter", "John", "Pilate"], correctIndex: 0, verseNumber: 40))
        let questions = try #require(QuestionSource.validated(candidates, passage: Fixtures.bsb, day: Fixtures.today))
        #expect(questions[0].verseNumber == nil)
    }

    @Test("Generated questions are checked by the same gate")
    func sameGate() throws {
        let questions = try #require(QuestionSource.validated(Self.good, passage: Fixtures.bsb, day: Fixtures.today))
        let right = Dictionary(uniqueKeysWithValues: questions.map { ($0.id, $0.correctIndex) })
        #expect(AnswerCheck.verdict(questions: questions, answers: right) == .passed)
    }
}

@Suite("Question source: excerpt for the model")
struct ModelExcerptTests {
    @Test("A short passage goes whole")
    func short() {
        #expect(QuestionSource.modelExcerpt(of: Fixtures.bsb, day: Fixtures.today) == Fixtures.bsb)
    }

    @Test("A long passage is trimmed to consecutive verses within the word budget")
    func long() {
        let passage = Fixtures.longPassage(verses: 176, wordsPerVerse: 20)
        let excerpt = QuestionSource.modelExcerpt(of: passage, day: Fixtures.today, maxWords: 300)
        let numbers = excerpt.verses.map(\.number)
        let wordCount = excerpt.verses.reduce(0) { $0 + $1.text.split(separator: " ").count }
        #expect(wordCount <= 300)
        #expect(wordCount >= 150)
        #expect(numbers == Array((numbers.first ?? 0)...(numbers.last ?? 0)))
        #expect(excerpt.translation == .bsb)
        #expect(excerpt == QuestionSource.modelExcerpt(of: passage, day: Fixtures.today, maxWords: 300))
    }

    @Test("A single verse longer than the budget is still returned")
    func hugeVerse() {
        let passage = Fixtures.longPassage(verses: 1, wordsPerVerse: 50)
        #expect(QuestionSource.modelExcerpt(of: passage, day: Fixtures.today, maxWords: 10).verses.count == 1)
    }

    @Test("NIV text is never accepted as model input")
    func refusesNIV() {
        #expect(QuestionSource.modelExcerpt(of: Fixtures.niv, day: Fixtures.today).verses.isEmpty)
    }
}
