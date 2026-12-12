import Foundation

/// A wall-clock time of day in local time, e.g. 08:30.
public struct ClockTime: Hashable, Comparable, Sendable, Codable {
    public let hour: Int
    public let minute: Int

    public init(hour: Int, minute: Int) {
        precondition((0..<24).contains(hour) && (0..<60).contains(minute), "Invalid clock time")
        self.hour = hour
        self.minute = minute
    }

    public var minutesSinceMidnight: Int { hour * 60 + minute }

    public static func < (lhs: ClockTime, rhs: ClockTime) -> Bool {
        lhs.minutesSinceMidnight < rhs.minutesSinceMidnight
    }
}

/// The fixed daily boundaries (D7, D8, spec "Practice day").
public struct ScheduleConfig: Hashable, Sendable, Codable {
    /// Start of a practice day; everything is blocked from here.
    public let reset: ClockTime
    /// Earliest time anything unlocks.
    public let morningRelease: ClockTime
    /// Feeds, games and Slack block again from here.
    public let eveningBlock: ClockTime

    public init(reset: ClockTime, morningRelease: ClockTime, eveningBlock: ClockTime) {
        self.reset = reset
        self.morningRelease = morningRelease
        self.eveningBlock = eveningBlock
    }

    public static let standard = ScheduleConfig(
        reset: ClockTime(hour: 4, minute: 0),
        morningRelease: ClockTime(hour: 8, minute: 30),
        eveningBlock: ClockTime(hour: 20, minute: 0)
    )
}
