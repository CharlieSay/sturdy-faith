import Foundation
import FaithModels

/// Why a group is blocked.
public enum BlockReason: String, Hashable, Sendable, Codable {
    /// From the reset (04:00) until the morning release (08:30).
    case beforeRelease
    /// Feeds and games only: inside 08:30 to 20:00 but today's practice is not done.
    case awaitingPractice
    /// From the evening block (20:00) until the next reset.
    case evening
}

/// Why a group is unblocked.
public enum UnblockReason: String, Hashable, Sendable, Codable {
    /// The schedule (and, for feeds and games, the practice) allows it.
    case released
    /// The schedule would block it, but an override is running.
    case overrideActive
}

/// One group's state right now.
public enum GroupStatus: Hashable, Sendable, CustomStringConvertible {
    case blocked(BlockReason)
    case unblocked(UnblockReason)

    public var isBlocked: Bool {
        if case .blocked = self { return true }
        return false
    }

    public var description: String {
        switch self {
        case .blocked(let reason): "blocked(\(reason.rawValue))"
        case .unblocked(let reason): "unblocked(\(reason.rawValue))"
        }
    }
}

/// The Day Policy's answer for one instant.
public struct BlockPlan: Hashable, Sendable {
    /// The practice day containing `now`.
    public let practiceDay: PracticeDay
    public let feedsAndGames: GroupStatus
    public let slack: GroupStatus
    public let whatsApp: GroupStatus
    /// The earliest instant after `now` at which this plan could change: a schedule boundary,
    /// or an override starting or ending. Re-evaluate the policy then.
    public let nextBoundary: Date
    /// True when Screen Time is not authorised, so the plan cannot be enforced.
    public let protectionOff: Bool

    public init(
        practiceDay: PracticeDay,
        feedsAndGames: GroupStatus,
        slack: GroupStatus,
        whatsApp: GroupStatus,
        nextBoundary: Date,
        protectionOff: Bool
    ) {
        self.practiceDay = practiceDay
        self.feedsAndGames = feedsAndGames
        self.slack = slack
        self.whatsApp = whatsApp
        self.nextBoundary = nextBoundary
        self.protectionOff = protectionOff
    }

    /// The status of `group`.
    public func status(of group: BlockGroup) -> GroupStatus {
        switch group {
        case .feedsAndGames: feedsAndGames
        case .slack: slack
        case .whatsApp: whatsApp
        }
    }
}
