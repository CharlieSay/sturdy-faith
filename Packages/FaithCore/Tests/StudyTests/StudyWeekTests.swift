import Foundation
import Testing
@testable import Study

@Suite("Study week (Mon to Sun practice days)")
struct StudyWeekTests {
    @Test(arguments: [
        ("2026-12-10T10:00:00Z", "2026-12-07"), // Thu
        ("2026-12-07T04:00:00Z", "2026-12-07"), // Mon at reset
        ("2026-12-07T03:59:00Z", "2026-11-30"), // Mon before reset is still Sunday
        ("2026-12-13T23:00:00Z", "2026-12-07"), // Sun night
        ("2026-12-14T03:59:00Z", "2026-12-07"), // early Mon still belongs to Sunday
        ("2026-12-14T04:00:00Z", "2026-12-14"), // new week
    ])
    func weekStartsOnMonday(at: String, monday: String) {
        let week = StudyWeek.containing(instant(at), in: london)
        #expect(week.monday.id == monday)
        #expect(week.days.count == 7)
        #expect(week.days.first == week.monday)
    }

    @Test func countsOnlyCompletionsInsideTheWeek() {
        let week = StudyWeek.containing(instant("2026-12-10T10:00:00Z"), in: london)
        let completions = [
            "2026-12-06T10:00:00Z", // previous Sunday: out
            "2026-12-07T09:00:00Z", // Mon: in
            "2026-12-10T09:30:00Z", // Thu: in
            "2026-12-13T20:00:00Z", // Sun: in
            "2026-12-14T03:00:00Z", // Mon 03:00 still Sunday's practice day: in
            "2026-12-14T05:00:00Z", // next Mon: out
        ].map(instant)
        #expect(week.count(of: completions, in: london) == 4)
    }

    @Test func emptyWeekCountsZero() {
        let week = StudyWeek.containing(instant("2026-12-10T10:00:00Z"), in: london)
        #expect(week.count(of: [], in: london) == 0)
    }
}
