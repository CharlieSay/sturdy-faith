import FaithModels
import Foundation

/// Fixed weekly study slots (D13, D17): Tuesday, Wednesday and Thursday at 09:00 local time.
/// A weekly target only. It never touches the daily practice unlock.
public struct StudySlotSchedule: Hashable, Sendable {
    /// Gregorian weekdays, 1 = Sunday ... 7 = Saturday.
    public let weekdays: [Int]
    public let time: ClockTime

    public init(weekdays: [Int], time: ClockTime) {
        precondition(!weekdays.isEmpty && weekdays.allSatisfy((1...7).contains), "Invalid weekdays")
        self.weekdays = weekdays.sorted()
        self.time = time
    }

    public static let standard = StudySlotSchedule(weekdays: [3, 4, 5], time: ClockTime(hour: 9, minute: 0))

    /// The first slot strictly after `instant`, in `timeZone`.
    /// Built from wall-clock components per day, so clock changes never shift it.
    public func nextSlot(after instant: Date, in timeZone: TimeZone) -> Date {
        let calendar = Self.calendar(timeZone)
        let today = calendar.startOfDay(for: instant)
        for offset in 0...7 {
            guard
                let day = calendar.date(byAdding: .day, value: offset, to: today),
                weekdays.contains(calendar.component(.weekday, from: day)),
                let slot = slotInstant(on: day, calendar: calendar),
                slot > instant
            else { continue }
            return slot
        }
        return .distantFuture
    }

    /// One repeating calendar trigger per weekday, matched on local wall-clock time.
    public var repeatingTriggers: [DateComponents] {
        weekdays.map { DateComponents(hour: time.hour, minute: time.minute, weekday: $0) }
    }

    private func slotInstant(on day: Date, calendar: Calendar) -> Date? {
        var parts = calendar.dateComponents([.year, .month, .day], from: day)
        parts.hour = time.hour
        parts.minute = time.minute
        return calendar.date(from: parts)
    }

    private static func calendar(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
