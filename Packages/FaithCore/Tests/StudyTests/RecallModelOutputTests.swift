import Foundation
import Testing
@testable import Study

@Suite("Recall: model prompt and output checks")
struct RecallModelOutputTests {
    let notes = [
        note(lesson: 1, at: "2026-12-01T10:00:00Z", claim: "foo is the claim of the first lesson", apply: "pray"),
        note(lesson: 2, at: "2026-12-02T10:00:00Z", claim: "bar", scripture: "John 1"),
    ]

    @Test func validOutputBecomesTwoGeneratedQuestions() throws {
        let items = [
            GeneratedRecall(noteNumber: 2, question: "Which passage did you link to the claim?"),
            GeneratedRecall(noteNumber: 1, question: "  What did you plan to apply?  "),
        ]
        let questions = try #require(RecallPlanner.validate(items, against: notes))
        #expect(questions.map(\.prompt) == ["Which passage did you link to the claim?", "What did you plan to apply?"])
        #expect(questions.map(\.note.lessonNumber) == [2, 1])
        #expect(questions.allSatisfy { $0.source == .generated })
        #expect(questions[1].reveal == [
            RecallReveal(label: "Main claim", text: "foo is the claim of the first lesson"),
            RecallReveal(label: "What I'll apply", text: "pray"),
        ])
    }

    @Test(arguments: [
        // wrong count
        [GeneratedRecall(noteNumber: 1, question: "What was it?")],
        [
            GeneratedRecall(noteNumber: 1, question: "One?"),
            GeneratedRecall(noteNumber: 2, question: "Two?"),
            GeneratedRecall(noteNumber: 1, question: "Three?"),
        ],
        // note number out of range
        [GeneratedRecall(noteNumber: 0, question: "One?"), GeneratedRecall(noteNumber: 2, question: "Two?")],
        [GeneratedRecall(noteNumber: 1, question: "One?"), GeneratedRecall(noteNumber: 3, question: "Two?")],
        // blank or duplicate questions
        [GeneratedRecall(noteNumber: 1, question: "   "), GeneratedRecall(noteNumber: 2, question: "Two?")],
        [GeneratedRecall(noteNumber: 1, question: "Same?"), GeneratedRecall(noteNumber: 2, question: " same? ")],
        // too long
        [
            GeneratedRecall(noteNumber: 1, question: String(repeating: "foobar ", count: 40) + "?"),
            GeneratedRecall(noteNumber: 2, question: "Two?"),
        ],
        // gives the answer away
        [
            GeneratedRecall(noteNumber: 1, question: "Was it that foo is the claim of the first lesson?"),
            GeneratedRecall(noteNumber: 2, question: "Two?"),
        ],
    ])
    func badOutputIsRejected(items: [GeneratedRecall]) {
        #expect(RecallPlanner.validate(items, against: notes) == nil)
    }

    @Test func planUsesTheFallbackWhenOutputIsBad() {
        let bad = [GeneratedRecall(noteNumber: 9, question: "foobar?")]
        let questions = RecallPlanner.plan(notes: notes, generated: bad, rotation: 0)
        #expect(questions.count == 2)
        #expect(questions.allSatisfy { $0.source == .mainClaim })
    }

    @Test func planUsesGoodModelOutput() {
        let good = [
            GeneratedRecall(noteNumber: 1, question: "One?"),
            GeneratedRecall(noteNumber: 2, question: "Two?"),
        ]
        let questions = RecallPlanner.plan(notes: notes, generated: good, rotation: 0)
        #expect(questions.map(\.prompt) == ["One?", "Two?"])
    }

    @Test func modelNotesAreTheMostRecentWithContentOldestFirst() {
        let many = (1...9).map { day in
            note(lesson: day, at: "2026-12-0\(day)T10:00:00Z", claim: day == 8 ? "" : "claim \(day)")
        }
        let selected = RecallPrompt.modelNotes(from: many)
        #expect(selected.map(\.lessonNumber) == [3, 4, 5, 6, 7, 9])
    }

    @Test func promptNumbersNotesAndTruncatesLongFields() {
        let long = String(repeating: "a", count: 500)
        let text = RecallPrompt.text(for: [note(lesson: 5, claim: long), note(lesson: 6, claim: "foobar")])
        #expect(text.contains("Note 1 (lesson 5)"))
        #expect(text.contains("Note 2 (lesson 6)"))
        #expect(text.contains("Main claim: foobar"))
        #expect(!text.contains(String(repeating: "a", count: RecallPrompt.fieldLimit + 1)))
        #expect(text.contains(String(repeating: "a", count: RecallPrompt.fieldLimit)))
    }

    @Test func promptLeavesOutEmptyFields() {
        let text = RecallPrompt.text(for: [note(lesson: 5, claim: "foobar")])
        #expect(!text.contains("Supporting Scripture"))
        #expect(!text.contains("still question"))
    }
}
