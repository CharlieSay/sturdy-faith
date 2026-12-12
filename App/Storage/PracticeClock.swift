import FaithModels
import Foundation

/// The one place the app turns "now" into a practice day. Follows the phone's current
/// time zone, including changes made while the app is running.
enum PracticeClock {
    static var timeZone: TimeZone { .autoupdatingCurrent }

    /// The practice day (04:00 to 04:00) containing `now`.
    static func today(now: Date = .now) -> PracticeDay {
        PracticeDay.containing(now, in: timeZone)
    }

    /// How long until the practice day containing `now` ends. At least one second, so a caller
    /// waiting on it can never spin.
    static func secondsUntilNextReset(after now: Date = .now) -> TimeInterval {
        max(1, today(now: now).end(in: timeZone).timeIntervalSince(now))
    }
}
