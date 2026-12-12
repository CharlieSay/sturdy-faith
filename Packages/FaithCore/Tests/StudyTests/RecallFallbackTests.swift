import Foundation
import Testing
@testable import Study

@Suite("Recall fallback: re-ask a past main claim")
struct RecallFallbackTests {
    @Test func noNotesMeansNoQuestions() {
        #expect(RecallPlanner.fallback(from: [], rotation: 0).isEmpty)
        #expect(RecallPlanner.plan(notes: [], generated: nil, rotation: 0).isEmpty)
    }

    @Test func blankMainClaimsAreSkipped() {
        let notes = [note(lesson: 1, claim: "   "), note(lesson: 2, claim: "", apply: "foobar")]
        #expect(RecallPlanner.fallback(from: notes, rotation: 0).isEmpty)
    }

    @Test func notesWithoutALessonAreSkipped() {
        let notes = [note(lesson: nil, claim: "foobar")]
        #expect(RecallPlanner.fallback(from: notes, rotation: 0).isEmpty)
    }

    @Test func oneNoteGivesOneQuestionAndShowsHisClaimAfter() {
        let questions = RecallPlanner.fallback(from: [note(lesson: 3, claim: "  foobar \n")], rotation: 0)
        #expect(questions.count == 1)
        #expect(questions.first?.prompt == "What was the main claim of lesson 3?")
        #expect(questions.first?.source == .mainClaim)
        #expect(questions.first?.reveal == [RecallReveal(label: "Main claim", text: "foobar")])
    }

    @Test func latestNoteWinsForTheSameLesson() {
        let notes = [
            note(lesson: 3, at: "2026-12-01T10:00:00Z", claim: "foo"),
            note(lesson: 3, at: "2026-12-03T10:00:00Z", claim: "foobar"),
        ]
        let questions = RecallPlanner.fallback(from: notes, rotation: 0)
        #expect(questions.count == 1)
        #expect(questions.first?.reveal.first?.text == "foobar")
    }

    @Test(arguments: [
        (0, [1, 2]),
        (1, [2, 3]),
        (2, [3, 1]),
        (5, [3, 1]),
        (-1, [3, 1]),
    ])
    func rotationWalksThroughLessonsOldestFirst(rotation: Int, lessons: [Int]) {
        let notes = [
            note(lesson: 2, at: "2026-12-02T10:00:00Z", claim: "bar"),
            note(lesson: 1, at: "2026-12-01T10:00:00Z", claim: "foo"),
            note(lesson: 3, at: "2026-12-03T10:00:00Z", claim: "foobar"),
        ]
        let questions = RecallPlanner.fallback(from: notes, rotation: rotation)
        #expect(questions.map(\.note.lessonNumber) == lessons)
    }

    @Test func planFallsBackWhenTheModelGaveNothing() {
        let notes = [note(lesson: 1, claim: "foo"), note(lesson: 2, at: "2026-12-02T10:00:00Z", claim: "foobar")]
        let questions = RecallPlanner.plan(notes: notes, generated: nil, rotation: 0)
        #expect(questions.map(\.prompt) == [
            "What was the main claim of lesson 1?",
            "What was the main claim of lesson 2?",
        ])
        #expect(questions.allSatisfy { $0.source == .mainClaim })
    }

    @Test(arguments: [
        (true, 2, true),
        (true, 1, false),
        (true, 0, false),
        (false, 5, false),
    ])
    func modelIsTriedOnlyWhenAvailableWithEnoughNotes(available: Bool, noteCount: Int, expected: Bool) {
        let notes = (0..<noteCount).map { note(lesson: $0 + 1, claim: "foobar \($0)") }
        #expect(RecallPlanner.shouldTryModel(notes: notes, modelAvailable: available) == expected)
    }

    @Test func descriptionsNeverContainNoteText() {
        let item = note(lesson: 4, claim: "foobar secret")
        let question = RecallPlanner.fallback(from: [item], rotation: 0)[0]
        for text in [String(describing: item), String(reflecting: item), String(describing: question), String(reflecting: question)] {
            #expect(!text.contains("foobar"))
        }
    }
}
