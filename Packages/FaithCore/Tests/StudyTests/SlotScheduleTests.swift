import Foundation
import Testing
@testable import Study

@Suite("Slot schedule (Tue/Wed/Thu 09:00 local)")
struct SlotScheduleTests {
    let schedule = StudySlotSchedule.standard

    @Test func standardIsTuesdayWednesdayThursdayAtNine() {
        #expect(schedule.weekdays == [3, 4, 5])
        #expect(schedule.time.hour == 9 && schedule.time.minute == 0)
    }

    // 2026-12-10 is a Thursday. London is on GMT in December.
    @Test(arguments: [
        ("2026-12-10T08:59:00Z", "2026-12-10T09:00:00Z"), // Thu just before
        ("2026-12-10T09:00:00Z", "2026-12-15T09:00:00Z"), // Thu exactly: strictly after
        ("2026-12-10T09:01:00Z", "2026-12-15T09:00:00Z"), // Thu just after
        ("2026-12-07T12:00:00Z", "2026-12-08T09:00:00Z"), // Mon -> Tue
        ("2026-12-08T10:00:00Z", "2026-12-09T09:00:00Z"), // Tue after slot -> Wed
        ("2026-12-12T12:00:00Z", "2026-12-15T09:00:00Z"), // Sat -> Tue
        ("2026-12-13T23:59:00Z", "2026-12-15T09:00:00Z"), // Sun night -> Tue
    ])
    func nextSlotInWinter(from: String, expected: String) {
        #expect(schedule.nextSlot(after: instant(from), in: london) == instant(expected))
    }

    // UK clocks go forward on Sun 29 March 2026 and back on Sun 25 October 2026.
    @Test(arguments: [
        ("2026-03-28T12:00:00Z", "2026-03-31T08:00:00Z"), // Sat GMT -> Tue 09:00 BST
        ("2026-03-26T09:30:00Z", "2026-03-31T08:00:00Z"), // Thu after slot, across the change
        ("2026-10-22T07:00:00Z", "2026-10-22T08:00:00Z"), // Thu 08:00 BST -> 09:00 BST
        ("2026-10-23T12:00:00Z", "2026-10-27T09:00:00Z"), // Fri BST -> Tue 09:00 GMT
    ])
    func nextSlotAcrossDaylightSaving(from: String, expected: String) {
        #expect(schedule.nextSlot(after: instant(from), in: london) == instant(expected))
    }

    @Test func nextSlotUsesTheGivenTimeZone() {
        // Thu 08:00 in New York (EST) -> Thu 09:00 EST.
        let from = instant("2026-12-10T13:00:00Z")
        #expect(schedule.nextSlot(after: from, in: newYork) == instant("2026-12-10T14:00:00Z"))
    }

    @Test func repeatingTriggersAreWallClockWeekdayTimes() {
        let expected = [3, 4, 5].map { DateComponents(hour: 9, minute: 0, weekday: $0) }
        #expect(schedule.repeatingTriggers == expected)
    }
}
