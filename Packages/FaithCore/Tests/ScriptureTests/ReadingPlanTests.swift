import FaithModels
import Foundation
import Testing
@testable import Scripture

@Suite("Reading plan")
struct ReadingPlanTests {
    /// One step in a scripted run of days.
    enum Step {
        /// Open the app on day N and expect this chapter.
        case shows(day: Int, String)
        /// Mark day N's chapter read.
        case read(day: Int)
        /// Pick a book (and chapter) on day N.
        case choose(day: Int, String, Int)
        /// Pick a book on day N, keeping day N's chapter (its questions or response have passed).
        case chooseKeeping(day: Int, String, Int)
    }

    struct Script: CustomTestStringConvertible, Sendable {
        let name: String
        let start: ReadingPosition
        let steps: [Step]
        var testDescription: String { name }
    }

    static let scripts: [Script] = [
        Script(name: "one chapter per day, same all day", start: pos("JHN", 1), steps: [
            .shows(day: 1, "JHN 1"), .read(day: 1), .shows(day: 1, "JHN 1"),
            .shows(day: 2, "JHN 2"), .shows(day: 2, "JHN 2"), .read(day: 2), .shows(day: 2, "JHN 2"),
            .shows(day: 3, "JHN 3"),
        ]),
        Script(name: "missed days do not skip a chapter", start: pos("JHN", 1), steps: [
            .read(day: 1), .shows(day: 2, "JHN 2"), .shows(day: 5, "JHN 2"), .read(day: 5),
            .shows(day: 6, "JHN 3"),
        ]),
        Script(name: "reading twice in a day advances once", start: pos("MRK", 1), steps: [
            .read(day: 1), .read(day: 1), .shows(day: 2, "MRK 2"),
        ]),
        Script(name: "end of book rolls to next book", start: pos("JHN", 20), steps: [
            .read(day: 1), .read(day: 2), .shows(day: 2, "JHN 21"), .shows(day: 3, "ACT 1"),
        ]),
        Script(name: "one-chapter book", start: pos("PHM", 1), steps: [
            .read(day: 1), .shows(day: 2, "HEB 1"),
        ]),
        Script(name: "Malachi to Matthew", start: pos("MAL", 4), steps: [
            .read(day: 1), .shows(day: 2, "MAT 1"),
        ]),
        Script(name: "Revelation wraps to Genesis", start: pos("REV", 22), steps: [
            .read(day: 1), .shows(day: 2, "GEN 1"),
        ]),
        Script(name: "choosing a book before reading shows it today", start: pos("GEN", 1), steps: [
            .choose(day: 1, "ROM", 3), .shows(day: 1, "ROM 3"), .read(day: 1), .shows(day: 2, "ROM 4"),
        ]),
        Script(name: "choosing after reading keeps today and starts tomorrow", start: pos("GEN", 1), steps: [
            .read(day: 1), .choose(day: 1, "PSA", 23), .shows(day: 1, "GEN 1"), .shows(day: 2, "PSA 23"),
        ]),
        Script(name: "choosing while keeping today, then reading it", start: pos("GEN", 1), steps: [
            .chooseKeeping(day: 1, "PSA", 23), .shows(day: 1, "GEN 1"), .read(day: 1), .shows(day: 1, "GEN 1"),
            .shows(day: 2, "PSA 23"), .read(day: 2), .shows(day: 3, "PSA 24"),
        ]),
        Script(name: "choosing while keeping today, never read", start: pos("JHN", 4), steps: [
            .chooseKeeping(day: 1, "ROM", 1), .shows(day: 1, "JHN 4"), .shows(day: 2, "ROM 1"),
        ]),
        Script(name: "choosing twice while keeping today", start: pos("JHN", 4), steps: [
            .chooseKeeping(day: 1, "ROM", 1), .chooseKeeping(day: 1, "ACT", 2), .shows(day: 1, "JHN 4"),
            .shows(day: 2, "ACT 2"),
        ]),
    ]

    @Test("Scripted days", arguments: scripts)
    func scripted(script: Script) throws {
        var state = ReadingPlanState(next: script.start, lastRead: nil)
        for step in script.steps {
            switch step {
            case let .shows(day, expected):
                let position = ReadingPlan.position(on: Self.day(day), state: state)
                #expect("\(position.bookCode) \(position.chapter)" == expected, "day \(day)")
            case let .read(day):
                state = ReadingPlan.markRead(on: Self.day(day), state: state)
            case let .choose(_, code, chapter):
                state = try ReadingPlan.choose(bookCode: code, chapter: chapter, state: state)
            case let .chooseKeeping(day, code, chapter):
                state = try ReadingPlan.choose(bookCode: code, chapter: chapter, state: state, keeping: Self.day(day))
            }
        }
    }

    @Test("Uses the 04:00 practice day, not the calendar day")
    func practiceDayBoundary() throws {
        let london = try #require(TimeZone(identifier: "Europe/London"))
        let lateNight = try Self.instant("2026-12-10T23:30:00Z")
        let beforeReset = try Self.instant("2026-12-11T03:59:00Z")
        let afterReset = try Self.instant("2026-12-11T04:00:00Z")
        var state = ReadingPlanState(next: Self.pos("JHN", 1), lastRead: nil)
        state = ReadingPlan.markRead(on: PracticeDay.containing(lateNight, in: london), state: state)

        let sameDay = ReadingPlan.position(on: PracticeDay.containing(beforeReset, in: london), state: state)
        let nextDay = ReadingPlan.position(on: PracticeDay.containing(afterReset, in: london), state: state)
        #expect(sameDay == Self.pos("JHN", 1))
        #expect(nextDay == Self.pos("JHN", 2))
    }

    @Test("Choosing validates book and chapter", arguments: [
        ("XYZ", 1, ScriptureError.unknownBook("XYZ")),
        ("JHN", 22, ScriptureError.chapterOutOfRange(bookCode: "JHN", chapter: 22)),
        ("JHN", 0, ScriptureError.chapterOutOfRange(bookCode: "JHN", chapter: 0)),
    ])
    func chooseValidation(code: String, chapter: Int, error: ScriptureError) {
        #expect(throws: error) { try ReadingPlan.choose(bookCode: code, chapter: chapter, state: ReadingPlan.initial) }
    }

    @Test("Reference for a position") func reference() throws {
        #expect(try ReadingPlan.reference(for: Self.pos("PSA", 23)).description == "Psalm 23")
        #expect(try ReadingPlan.reference(for: Self.pos("1CO", 13)).description == "1 Corinthians 13")
        #expect(throws: ScriptureError.unknownBook("XYZ")) { try ReadingPlan.reference(for: Self.pos("XYZ", 1)) }
    }

    @Test("An unknown stored book restarts at Genesis") func unknownStoredBook() {
        #expect(ReadingPlan.position(after: Self.pos("XYZ", 3)) == Self.pos("GEN", 1))
    }

    @Test("Starts at Genesis 1 until a book is chosen") func initial() {
        #expect(ReadingPlan.position(on: Self.day(1), state: ReadingPlan.initial) == Self.pos("GEN", 1))
    }

    static func pos(_ code: String, _ chapter: Int) -> ReadingPosition {
        ReadingPosition(bookCode: code, chapter: chapter)
    }

    static func day(_ n: Int) -> PracticeDay {
        PracticeDay(year: 2026, month: 12, day: n)
    }

    static func instant(_ iso: String) throws -> Date {
        try Date(iso, strategy: .iso8601)
    }
}
