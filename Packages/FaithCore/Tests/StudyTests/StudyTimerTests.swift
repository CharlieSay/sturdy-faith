import Foundation
import Testing
@testable import Study

@Suite("30-minute study timer")
struct StudyTimerTests {
    let start = instant("2026-12-10T09:00:00Z")
    let timer = StudyTimer.standard

    @Test func standardIsThirtyMinutes() {
        #expect(timer.plannedSeconds == 1800)
    }

    @Test(arguments: [
        (-30.0, 1800.0, false),
        (0.0, 1800.0, false),
        (60.0, 1740.0, false),
        (1799.0, 1.0, false),
        (1800.0, 0.0, true),
        (5000.0, 0.0, true),
    ])
    func remainingCountsDownAndStopsAtZero(offset: Double, remaining: Double, finished: Bool) {
        let now = start.addingTimeInterval(offset)
        #expect(timer.remaining(startedAt: start, now: now) == remaining)
        #expect(timer.isFinished(startedAt: start, now: now) == finished)
    }

    @Test(arguments: [
        (-10.0, 0),
        (0.0, 0),
        (61.4, 61),
        (1200.0, 1200),
        (1800.0, 1800),
        (9000.0, 1800),
    ])
    func savedDurationIsElapsedCappedAtThePlan(offset: Double, seconds: Int) {
        #expect(timer.durationSeconds(startedAt: start, endedAt: start.addingTimeInterval(offset)) == seconds)
    }
}
