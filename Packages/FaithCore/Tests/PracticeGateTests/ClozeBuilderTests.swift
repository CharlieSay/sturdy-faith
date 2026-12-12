import FaithModels
import Foundation
import Testing
@testable import PracticeGate

@Suite("Cloze questions")
struct ClozeBuilderTests {
    static let days: [PracticeDay] = (0..<10).map { Fixtures.daysAgo($0) }

    @Test("Two questions with four distinct choices, one correct, from two verses", arguments: days)
    func shape(day: PracticeDay) throws {
        let questions = ClozeBuilder.questions(from: Fixtures.bsb, day: day)
        #expect(questions.count == 2)
        #expect(Set(questions.compactMap(\.verseNumber)).count == 2)
        for question in questions {
            #expect(question.source == .cloze)
            #expect(question.choices.count == 4)
            #expect(Set(question.choices.map { $0.lowercased() }).count == 4)
            #expect(question.choices.indices.contains(question.correctIndex))
            #expect(question.prompt.contains(ClozeBuilder.blank))
        }
    }

    @Test("Filling the blank with the answer gives back the verse", arguments: days)
    func blankRestores(day: PracticeDay) throws {
        for question in ClozeBuilder.questions(from: Fixtures.bsb, day: day) {
            let verse = try #require(Fixtures.bsb.verses.first { $0.number == question.verseNumber })
            let answer = question.choices[question.correctIndex]
            let restored = question.prompt.replacingOccurrences(of: ClozeBuilder.blank, with: answer)
            #expect(restored.lowercased() == verse.text.lowercased())
        }
    }

    @Test("Choices are distinctive words from the passage", arguments: days)
    func choicesFromPassage(day: PracticeDay) {
        let passageWords = Set(TextTools.words(in: Fixtures.bsb.plainText).map { $0.lowercased() })
        for question in ClozeBuilder.questions(from: Fixtures.bsb, day: day) {
            for choice in question.choices {
                #expect(passageWords.contains(choice.lowercased()))
                #expect(!TextTools.isStopword(choice.lowercased()))
            }
        }
    }

    @Test("Stable for the same day and passage")
    func stable() {
        let first = ClozeBuilder.questions(from: Fixtures.bsb, day: Fixtures.today)
        let second = ClozeBuilder.questions(from: Fixtures.bsb, day: Fixtures.today)
        #expect(first == second)
        #expect(first.map(\.id) == ["2026-12-10-cloze-1", "2026-12-10-cloze-2"])
    }

    @Test("Change from day to day")
    func variesByDay() {
        let sets = Set(Self.days.map { ClozeBuilder.questions(from: Fixtures.bsb, day: $0).map(\.prompt) })
        #expect(sets.count > 3)
    }

    @Test("A one-verse passage still gives two questions")
    func singleVerse() {
        let psalm = Passage(
            reference: PassageReference(bookCode: "PSA", bookName: "Psalms", chapter: 117),
            translation: .bsb,
            verses: [Verse(number: 1, text: "Praise the LORD, all you nations! Extol Him, all you peoples! For great is His loving devotion toward us, and the faithfulness of the LORD endures forever. Hallelujah!")]
        )
        let questions = ClozeBuilder.questions(from: psalm, day: Fixtures.today)
        #expect(questions.count == 2)
        #expect(questions[0].choices[questions[0].correctIndex] != questions[1].choices[questions[1].correctIndex])
    }

    @Test("Too little text gives no questions rather than bad ones")
    func tooLittle() {
        let tiny = Passage(reference: Fixtures.john3, translation: .bsb, verses: [Verse(number: 1, text: "Jesus wept.")])
        #expect(ClozeBuilder.questions(from: tiny, day: Fixtures.today).isEmpty)
    }
}
