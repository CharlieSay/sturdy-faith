import Foundation
import Testing
import FaithModels
@testable import DayPolicy

@Suite("Day Policy: schedule boundaries and practice")
struct ScheduleTests {
    struct BoundaryCase: Sendable, CustomTestStringConvertible {
        let hour: Int
        let minute: Int
        let practiceDone: Bool
        let expected: Expected

        var testDescription: String {
            String(format: "%02d:%02d done=%@", hour, minute, practiceDone ? "yes" : "no")
        }
    }

    static let boundaryCases: [BoundaryCase] = [
        BoundaryCase(hour: 3, minute: 59, practiceDone: false, expected: Expected(evening, evening, released)),
        BoundaryCase(hour: 3, minute: 59, practiceDone: true, expected: Expected(evening, evening, released)),
        BoundaryCase(hour: 4, minute: 0, practiceDone: false, expected: .all(beforeRelease)),
        BoundaryCase(hour: 4, minute: 0, practiceDone: true, expected: .all(beforeRelease)),
        BoundaryCase(hour: 8, minute: 29, practiceDone: false, expected: .all(beforeRelease)),
        BoundaryCase(hour: 8, minute: 29, practiceDone: true, expected: .all(beforeRelease)),
        BoundaryCase(hour: 8, minute: 30, practiceDone: false, expected: Expected(awaiting, released, released)),
        BoundaryCase(hour: 8, minute: 30, practiceDone: true, expected: .all(released)),
        BoundaryCase(hour: 19, minute: 59, practiceDone: false, expected: Expected(awaiting, released, released)),
        BoundaryCase(hour: 19, minute: 59, practiceDone: true, expected: .all(released)),
        BoundaryCase(hour: 20, minute: 0, practiceDone: false, expected: Expected(evening, evening, released)),
        BoundaryCase(hour: 20, minute: 0, practiceDone: true, expected: Expected(evening, evening, released)),
        BoundaryCase(hour: 23, minute: 59, practiceDone: true, expected: Expected(evening, evening, released)),
    ]

    @Test(arguments: boundaryCases)
    func boundaries(_ c: BoundaryCase) {
        let now = at(2027, 6, 15, c.hour, c.minute)
        let completions = c.practiceDone ? [completionForDay(containing: now)] : []
        let plan = BlockPolicy.plan(for: makeInput(now: now, completions: completions))
        #expect(Expected(plan) == c.expected)
    }

    struct PracticeCase: Sendable, CustomTestStringConvertible {
        let label: String
        /// Completion time on 2027-06-15 (practice day 2027-06-15).
        let doneAt: (hour: Int, minute: Int)
        /// Evaluation time; `day` is the calendar day in June 2027.
        let now: (day: Int, hour: Int, minute: Int)
        let expectedFeeds: GroupStatus

        var testDescription: String { label }
    }

    static let practiceCases: [PracticeCase] = [
        PracticeCase(label: "done 05:30, at 06:00", doneAt: (5, 30), now: (15, 6, 0), expectedFeeds: beforeRelease),
        PracticeCase(label: "done 05:30, at 08:29", doneAt: (5, 30), now: (15, 8, 29), expectedFeeds: beforeRelease),
        PracticeCase(label: "done 05:30, at 08:30", doneAt: (5, 30), now: (15, 8, 30), expectedFeeds: released),
        PracticeCase(label: "done 10:00, at 09:59", doneAt: (10, 0), now: (15, 9, 59), expectedFeeds: awaiting),
        PracticeCase(label: "done 10:00, at 10:00", doneAt: (10, 0), now: (15, 10, 0), expectedFeeds: released),
        PracticeCase(label: "done 19:30, at 19:29", doneAt: (19, 30), now: (15, 19, 29), expectedFeeds: awaiting),
        PracticeCase(label: "done 19:30, at 19:30", doneAt: (19, 30), now: (15, 19, 30), expectedFeeds: released),
        PracticeCase(label: "done 19:30, at 20:00", doneAt: (19, 30), now: (15, 20, 0), expectedFeeds: evening),
        PracticeCase(label: "done 21:00, at 21:00", doneAt: (21, 0), now: (15, 21, 0), expectedFeeds: evening),
        PracticeCase(label: "done 21:00, at 23:30", doneAt: (21, 0), now: (15, 23, 30), expectedFeeds: evening),
        PracticeCase(label: "done 21:00, next day 08:30", doneAt: (21, 0), now: (16, 8, 30), expectedFeeds: awaiting),
        PracticeCase(label: "done 10:00, next day 10:00 (missed day)", doneAt: (10, 0), now: (16, 10, 0), expectedFeeds: awaiting),
        PracticeCase(label: "done 10:00, next day 03:00 (same practice day)", doneAt: (10, 0), now: (16, 3, 0), expectedFeeds: evening),
    ]

    @Test(arguments: practiceCases)
    func practiceCompletion(_ c: PracticeCase) {
        let day = PracticeDay(year: 2027, month: 6, day: 15)
        let completion = PracticeCompletion(
            practiceDay: day,
            completedAt: at(2027, 6, 15, c.doneAt.hour, c.doneAt.minute)
        )
        let now = at(2027, 6, c.now.day, c.now.hour, c.now.minute)
        let plan = BlockPolicy.plan(for: makeInput(now: now, completions: [completion]))
        #expect(plan.feedsAndGames == c.expectedFeeds)
    }

    @Test func missedDayYesterdaysCompletionDoesNotCountToday() {
        let yesterday = PracticeCompletion(
            practiceDay: PracticeDay(year: 2027, month: 6, day: 14),
            completedAt: at(2027, 6, 14, 7, 0)
        )
        for (hour, minute) in [(8, 30), (12, 0), (19, 59)] {
            let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, hour, minute), completions: [yesterday]))
            #expect(Expected(plan) == Expected(awaiting, released, released))
        }
    }

    @Test func completionFromAnotherDayAmongSeveralIsIgnored() {
        let now = at(2027, 6, 15, 12, 0)
        let old = PracticeCompletion(practiceDay: PracticeDay(year: 2027, month: 6, day: 13), completedAt: at(2027, 6, 13, 9, 0))
        let today = PracticeCompletion(practiceDay: PracticeDay(year: 2027, month: 6, day: 15), completedAt: at(2027, 6, 15, 9, 0))
        #expect(BlockPolicy.plan(for: makeInput(now: now, completions: [old])).feedsAndGames == awaiting)
        #expect(BlockPolicy.plan(for: makeInput(now: now, completions: [old, today])).feedsAndGames == released)
    }

    @Test func completionStampedAfterNowDoesNotCountYet() {
        let later = PracticeCompletion(practiceDay: PracticeDay(year: 2027, month: 6, day: 15), completedAt: at(2027, 6, 15, 11, 0))
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 10, 0), completions: [later]))
        #expect(plan.feedsAndGames == awaiting)
    }

    struct SundayCase: Sendable, CustomTestStringConvertible {
        let hour: Int
        let minute: Int
        let expected: Expected
        var testDescription: String { String(format: "Sunday %02d:%02d", hour, minute) }
    }

    static let sundayCases: [SundayCase] = [
        SundayCase(hour: 4, minute: 0, expected: .all(beforeRelease)),
        SundayCase(hour: 8, minute: 29, expected: .all(beforeRelease)),
        SundayCase(hour: 8, minute: 30, expected: .all(released)),
        SundayCase(hour: 19, minute: 59, expected: .all(released)),
        SundayCase(hour: 20, minute: 0, expected: Expected(evening, evening, released)),
    ]

    @Test(arguments: sundayCases)
    func sundayIsLikeAnyOtherDay(_ c: SundayCase) {
        let sunday = PracticeDay(year: 2027, month: 6, day: 13)
        #expect(sunday.weekday(in: london) == 1)
        let now = at(2027, 6, 13, c.hour, c.minute)
        let completion = PracticeCompletion(practiceDay: sunday, completedAt: at(2027, 6, 13, 6, 0))
        let plan = BlockPolicy.plan(for: makeInput(now: now, completions: [completion]))
        #expect(Expected(plan) == c.expected)
    }

    @Test func sundayWithoutPracticeAwaitsPractice() {
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 13, 11, 0)))
        #expect(Expected(plan) == Expected(awaiting, released, released))
    }
}
