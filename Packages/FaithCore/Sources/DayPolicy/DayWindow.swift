import Foundation
import FaithModels

/// Where `now` sits within its practice day.
enum DayPhase: Hashable, Sendable {
    /// Reset (04:00) up to the morning release (08:30).
    case beforeRelease
    /// Morning release (08:30) up to the evening block (20:00).
    case daytime
    /// Evening block (20:00) up to the next reset.
    case evening
}

/// The absolute instants of one practice day's boundaries, resolved in a time zone.
///
/// Resolving through `PracticeDay.instant(at:in:reset:)` keeps every boundary on local
/// wall time, so daylight-saving days are 23 or 25 hours long without special cases.
struct DayWindow: Hashable, Sendable {
    let practiceDay: PracticeDay
    let start: Date
    let release: Date
    let eveningBlock: Date
    let end: Date

    init(now: Date, timeZone: TimeZone, schedule: ScheduleConfig) {
        let reset = schedule.reset
        let day = PracticeDay.containing(now, in: timeZone, reset: reset)
        self.practiceDay = day
        self.start = day.start(in: timeZone, reset: reset)
        self.release = day.instant(at: schedule.morningRelease, in: timeZone, reset: reset)
        self.eveningBlock = day.instant(at: schedule.eveningBlock, in: timeZone, reset: reset)
        self.end = day.end(in: timeZone, reset: reset)
    }

    /// Every boundary of this practice day, in order.
    var boundaries: [Date] { [start, release, eveningBlock, end] }

    func phase(of instant: Date) -> DayPhase {
        if instant < release { return .beforeRelease }
        if instant < eveningBlock { return .daytime }
        return .evening
    }
}
