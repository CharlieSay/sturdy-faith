import Foundation

/// A practice day runs from the reset time (04:00 local) to the next reset.
/// Every date-based decision uses this, never the calendar day.
public struct PracticeDay: Hashable, Comparable, Sendable, Codable, CustomStringConvertible {
    /// The calendar date the practice day starts on, as "yyyy-MM-dd". Stable storage key.
    public let id: String
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
        self.id = String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// The practice day that contains `instant`, in `timeZone`.
    public static func containing(
        _ instant: Date,
        in timeZone: TimeZone,
        reset: ClockTime = ScheduleConfig.standard.reset
    ) -> PracticeDay {
        let calendar = Self.calendar(timeZone)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: instant)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let calendarDay = PracticeDay(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
        return minutes < reset.minutesSinceMidnight ? calendarDay.adding(days: -1, in: timeZone) : calendarDay
    }

    /// The instant this practice day starts (its reset), in `timeZone`.
    public func start(in timeZone: TimeZone, reset: ClockTime = ScheduleConfig.standard.reset) -> Date {
        instant(at: reset, in: timeZone)
    }

    /// The instant this practice day ends: the next day's reset.
    public func end(in timeZone: TimeZone, reset: ClockTime = ScheduleConfig.standard.reset) -> Date {
        adding(days: 1, in: timeZone).start(in: timeZone, reset: reset)
    }

    /// The instant of `time` on this practice day's calendar date.
    /// Times before the reset belong to the following calendar date.
    public func instant(
        at time: ClockTime,
        in timeZone: TimeZone,
        reset: ClockTime = ScheduleConfig.standard.reset
    ) -> Date {
        let base = time < reset ? adding(days: 1, in: timeZone) : self
        var parts = DateComponents()
        parts.year = base.year
        parts.month = base.month
        parts.day = base.day
        parts.hour = time.hour
        parts.minute = time.minute
        // A wall time skipped by a clock change resolves to the next valid instant.
        return Self.calendar(timeZone).date(from: parts) ?? Date.distantFuture
    }

    public func adding(days: Int, in timeZone: TimeZone) -> PracticeDay {
        let calendar = Self.calendar(timeZone)
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = 12
        guard
            let noon = calendar.date(from: parts),
            let moved = calendar.date(byAdding: .day, value: days, to: noon)
        else { return self }
        let m = calendar.dateComponents([.year, .month, .day], from: moved)
        return PracticeDay(year: m.year ?? year, month: m.month ?? month, day: m.day ?? day)
    }

    /// 1 = Sunday ... 7 = Saturday (Gregorian).
    public func weekday(in timeZone: TimeZone) -> Int {
        Self.calendar(timeZone).component(.weekday, from: instant(at: ClockTime(hour: 12, minute: 0), in: timeZone))
    }

    public static func < (lhs: PracticeDay, rhs: PracticeDay) -> Bool { lhs.id < rhs.id }

    public var description: String { id }

    static func calendar(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
