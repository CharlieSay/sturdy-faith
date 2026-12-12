import Foundation

/// The study session timer. Derived from the start instant, so it survives the app being suspended.
public struct StudyTimer: Hashable, Sendable {
    public let plannedSeconds: Int

    public init(plannedSeconds: Int) {
        precondition(plannedSeconds > 0, "Timer must be positive")
        self.plannedSeconds = plannedSeconds
    }

    public static let standard = StudyTimer(plannedSeconds: 30 * 60)

    /// Seconds left, between zero and the plan.
    public func remaining(startedAt start: Date, now: Date) -> TimeInterval {
        let planned = TimeInterval(plannedSeconds)
        return min(planned, max(0, planned - now.timeIntervalSince(start)))
    }

    public func isFinished(startedAt start: Date, now: Date) -> Bool {
        remaining(startedAt: start, now: now) == 0
    }

    /// Whole seconds studied, capped at the plan. Time spent writing notes afterwards doesn't count.
    public func durationSeconds(startedAt start: Date, endedAt end: Date) -> Int {
        let elapsed = Int(end.timeIntervalSince(start).rounded(.down))
        return min(plannedSeconds, max(0, elapsed))
    }
}
