import Foundation
import FaithModels

/// The groups of apps the Day Policy decides on.
public enum BlockGroup: String, CaseIterable, Hashable, Sendable, Codable {
    /// Social feeds and games. Need 08:30 and the practice done.
    case feedsAndGames
    /// Slack, a work tool. Released 08:30 to 20:00 on time alone.
    case slack
    /// WhatsApp. Released from 08:30 until the next reset.
    case whatsApp
}

/// The Screen Time (FamilyControls) authorisation state, as the adapter reports it.
public enum ScreenTimeAuthorisation: String, Hashable, Sendable, Codable {
    case approved
    case notDetermined
    case denied
}

/// A completed practice, tagged with the practice day it was done for.
///
/// The policy only counts a completion whose `practiceDay` is the practice day containing
/// `now` and whose `completedAt` is not after `now`. Callers can pass every completion they
/// hold; earlier days are ignored, so a missed day never inherits yesterday's completion.
public struct PracticeCompletion: Hashable, Sendable, Codable {
    public let practiceDay: PracticeDay
    public let completedAt: Date

    public init(practiceDay: PracticeDay, completedAt: Date) {
        self.practiceDay = practiceDay
        self.completedAt = completedAt
    }
}

/// A request for a short unlock of every group.
///
/// The override is active from `requestedAt + 15 min` until `requestedAt + 30 min`.
/// A cancellation ends it at `cancelledAt`: cancelled before the start, it never applies;
/// cancelled during the window, it stops applying from `cancelledAt` on.
public struct OverrideRequest: Hashable, Sendable, Codable {
    /// Delay from the request to the start of the unlock.
    public static let delay: TimeInterval = 15 * 60
    /// How long the unlock lasts once it starts.
    public static let duration: TimeInterval = 15 * 60

    public let requestedAt: Date
    public let cancelledAt: Date?

    public init(requestedAt: Date, cancelledAt: Date?) {
        self.requestedAt = requestedAt
        self.cancelledAt = cancelledAt
    }

    /// When the unlock starts.
    public var startsAt: Date { requestedAt.addingTimeInterval(Self.delay) }

    /// When the unlock stops: the scheduled end, or the cancellation if that is earlier.
    public var endsAt: Date {
        let scheduledEnd = startsAt.addingTimeInterval(Self.duration)
        guard let cancelledAt else { return scheduledEnd }
        return min(scheduledEnd, cancelledAt)
    }

    /// Whether the unlock applies at `instant`. Half-open: `[startsAt, endsAt)`.
    public func isActive(at instant: Date) -> Bool {
        startsAt <= instant && instant < endsAt
    }
}

/// Everything the Day Policy needs. Time comes in here; the policy never reads the clock.
public struct PolicyInput: Hashable, Sendable {
    public let now: Date
    /// The phone's current time zone. All schedule times are local wall time in this zone.
    public let timeZone: TimeZone
    public let schedule: ScheduleConfig
    /// Practice completions; only the one for the practice day containing `now` counts.
    public let completions: [PracticeCompletion]
    public let overrides: [OverrideRequest]
    public let authorisation: ScreenTimeAuthorisation

    public init(
        now: Date,
        timeZone: TimeZone,
        schedule: ScheduleConfig,
        completions: [PracticeCompletion],
        overrides: [OverrideRequest],
        authorisation: ScreenTimeAuthorisation
    ) {
        self.now = now
        self.timeZone = timeZone
        self.schedule = schedule
        self.completions = completions
        self.overrides = overrides
        self.authorisation = authorisation
    }
}
