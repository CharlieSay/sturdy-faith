import Foundation
import Testing
@testable import FaithModels

private let london = TimeZone(identifier: "Europe/London")!

private func instant(_ text: String, _ tz: TimeZone = london) -> Date {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_GB_POSIX")
    formatter.timeZone = tz
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    guard let date = formatter.date(from: text) else { fatalError("Bad test date \(text)") }
    return date
}

@Suite("Practice day")
struct PracticeDayTests {
    @Test("Belongs to the day that started at the last 04:00", arguments: [
        ("2026-12-10 03:59", "2026-12-09"),
        ("2026-12-10 04:00", "2026-12-10"),
        ("2026-12-10 23:59", "2026-12-10"),
        ("2026-12-11 00:30", "2026-12-10"),
        ("2027-01-01 02:00", "2026-12-31"),
    ])
    func containing(time: String, expected: String) {
        #expect(PracticeDay.containing(instant(time), in: london).id == expected)
    }

    @Test("Starts at 04:00 and ends at the next 04:00")
    func bounds() {
        let day = PracticeDay(year: 2026, month: 12, day: 10)
        #expect(day.start(in: london) == instant("2026-12-10 04:00"))
        #expect(day.end(in: london) == instant("2026-12-11 04:00"))
    }

    @Test("Clock changes keep 04:00 local", arguments: [
        // UK clocks go forward 01:00 -> 02:00 on 2027-03-28, back 02:00 -> 01:00 on 2027-10-31.
        (PracticeDay(year: 2027, month: 3, day: 27), 23.0),
        (PracticeDay(year: 2027, month: 10, day: 30), 25.0),
        (PracticeDay(year: 2027, month: 6, day: 1), 24.0),
    ])
    func dst(day: PracticeDay, hours: Double) {
        let length = day.end(in: london).timeIntervalSince(day.start(in: london))
        #expect(length == hours * 3600)
    }

    @Test("Times before the reset fall on the next calendar date")
    func earlyTimes() {
        let day = PracticeDay(year: 2026, month: 12, day: 10)
        #expect(day.instant(at: ClockTime(hour: 2, minute: 0), in: london) == instant("2026-12-11 02:00"))
        #expect(day.instant(at: ClockTime(hour: 20, minute: 0), in: london) == instant("2026-12-10 20:00"))
    }

    @Test("Adding days crosses months and years")
    func adding() {
        #expect(PracticeDay(year: 2026, month: 12, day: 31).adding(days: 1, in: london).id == "2027-01-01")
        #expect(PracticeDay(year: 2027, month: 3, day: 1).adding(days: -1, in: london).id == "2027-02-28")
    }

    @Test("Sunday is weekday 1")
    func weekday() {
        #expect(PracticeDay(year: 2026, month: 12, day: 13).weekday(in: london) == 1)
    }

    @Test("Same instant gives different days in different zones")
    func zones() {
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!
        let at = instant("2026-12-10 20:00") // 05:00 next day in Tokyo
        #expect(PracticeDay.containing(at, in: london).id == "2026-12-10")
        #expect(PracticeDay.containing(at, in: tokyo).id == "2026-12-11")
    }
}
