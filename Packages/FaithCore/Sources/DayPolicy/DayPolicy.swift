import Foundation
import FaithModels

/// The Day Policy: the only place that decides what is blocked when (spec "Module: Day Policy").
///
/// Pure and deterministic: the same `PolicyInput` always gives the same `BlockPlan`.
/// Every clock time is local wall time on the practice day containing `now`, in `input.timeZone`.
public enum BlockPolicy {
    /// The block plan for `input.now`.
    ///
    /// Rules (D7, D8, D16, A2, A4):
    /// - Feeds and games are unblocked only from the morning release (08:30) until the
    ///   evening block (20:00), and only once today's practice is complete.
    /// - Slack is unblocked from 08:30 until 20:00.
    /// - WhatsApp is unblocked from 08:30 until the next reset (04:00).
    /// - An active override unblocks every group the schedule would block.
    /// - Missing Screen Time authorisation sets `protectionOff`; the plan is still computed.
    public static func plan(for input: PolicyInput) -> BlockPlan {
        let window = DayWindow(now: input.now, timeZone: input.timeZone, schedule: input.schedule)
        let phase = window.phase(of: input.now)
        let practiceDone = isPracticeDone(input.completions, on: window.practiceDay, by: input.now)
        let overrideActive = input.overrides.contains { $0.isActive(at: input.now) }

        func status(_ group: BlockGroup) -> GroupStatus {
            let scheduled = scheduledStatus(of: group, in: phase, practiceDone: practiceDone)
            return scheduled.isBlocked && overrideActive ? .unblocked(.overrideActive) : scheduled
        }

        return BlockPlan(
            practiceDay: window.practiceDay,
            feedsAndGames: status(.feedsAndGames),
            slack: status(.slack),
            whatsApp: status(.whatsApp),
            nextBoundary: nextBoundary(after: input.now, window: window, overrides: input.overrides),
            protectionOff: input.authorisation != .approved
        )
    }

    /// What the schedule alone says for `group`, before any override.
    static func scheduledStatus(of group: BlockGroup, in phase: DayPhase, practiceDone: Bool) -> GroupStatus {
        switch (phase, group) {
        case (.beforeRelease, _):
            .blocked(.beforeRelease)
        case (.daytime, .feedsAndGames):
            practiceDone ? .unblocked(.released) : .blocked(.awaitingPractice)
        case (.daytime, _), (.evening, .whatsApp):
            .unblocked(.released)
        case (.evening, _):
            .blocked(.evening)
        }
    }

    /// Whether a completion exists for `practiceDay` that happened no later than `now`.
    static func isPracticeDone(_ completions: [PracticeCompletion], on practiceDay: PracticeDay, by now: Date) -> Bool {
        completions.contains { $0.practiceDay == practiceDay && $0.completedAt <= now }
    }

    /// The earliest schedule boundary or override start/end strictly after `now`.
    static func nextBoundary(after now: Date, window: DayWindow, overrides: [OverrideRequest]) -> Date {
        let overrideEdges = overrides
            .filter { $0.startsAt < $0.endsAt }
            .flatMap { [$0.startsAt, $0.endsAt] }
        let candidates = window.boundaries + overrideEdges
        // The practice day's end is always after `now`, so a candidate always exists.
        return candidates.filter { $0 > now }.min() ?? window.end
    }
}
