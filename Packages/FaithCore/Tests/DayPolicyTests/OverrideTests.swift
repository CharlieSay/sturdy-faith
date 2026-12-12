import Foundation
import Testing
import FaithModels
@testable import DayPolicy

@Suite("Day Policy: overrides")
struct OverrideTests {
    struct OverrideCase: Sendable, CustomTestStringConvertible {
        let label: String
        let requested: (hour: Int, minute: Int)
        let cancelled: (hour: Int, minute: Int)?
        let now: (hour: Int, minute: Int)
        let expected: Expected
        let nextBoundary: (hour: Int, minute: Int)

        var testDescription: String { label }
    }

    // All on 2027-06-15 in London, practice not done.
    static let cases: [OverrideCase] = [
        OverrideCase(label: "pending", requested: (10, 0), cancelled: nil, now: (10, 0),
                     expected: Expected(awaiting, released, released), nextBoundary: (10, 15)),
        OverrideCase(label: "pending, one minute before start", requested: (10, 0), cancelled: nil, now: (10, 14),
                     expected: Expected(awaiting, released, released), nextBoundary: (10, 15)),
        OverrideCase(label: "active from requested+15", requested: (10, 0), cancelled: nil, now: (10, 15),
                     expected: Expected(overrideOn, released, released), nextBoundary: (10, 30)),
        OverrideCase(label: "active until just before requested+30", requested: (10, 0), cancelled: nil, now: (10, 29),
                     expected: Expected(overrideOn, released, released), nextBoundary: (10, 30)),
        OverrideCase(label: "expired at requested+30", requested: (10, 0), cancelled: nil, now: (10, 30),
                     expected: Expected(awaiting, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "cancelled before start never applies", requested: (10, 0), cancelled: (10, 5), now: (10, 15),
                     expected: Expected(awaiting, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "cancelled before start, pending window shows no boundary", requested: (10, 0),
                     cancelled: (10, 5), now: (10, 6),
                     expected: Expected(awaiting, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "cancelled mid-window, before cancel", requested: (10, 0), cancelled: (10, 20), now: (10, 19),
                     expected: Expected(overrideOn, released, released), nextBoundary: (10, 20)),
        OverrideCase(label: "cancelled mid-window, at cancel", requested: (10, 0), cancelled: (10, 20), now: (10, 20),
                     expected: Expected(awaiting, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "across 20:00, before evening", requested: (19, 50), cancelled: nil, now: (19, 59),
                     expected: Expected(awaiting, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "across 20:00, at evening", requested: (19, 50), cancelled: nil, now: (20, 0),
                     expected: Expected(evening, evening, released), nextBoundary: (20, 5)),
        OverrideCase(label: "across 20:00, active", requested: (19, 50), cancelled: nil, now: (20, 5),
                     expected: Expected(overrideOn, overrideOn, released), nextBoundary: (20, 20)),
        OverrideCase(label: "across 20:00, ended", requested: (19, 50), cancelled: nil, now: (20, 20),
                     expected: Expected(evening, evening, released), nextBoundary: (4, 0)),
        OverrideCase(label: "straddling 20:00, schedule wins before", requested: (19, 40), cancelled: nil, now: (19, 55),
                     expected: Expected(overrideOn, released, released), nextBoundary: (20, 0)),
        OverrideCase(label: "straddling 20:00, override after", requested: (19, 40), cancelled: nil, now: (20, 0),
                     expected: Expected(overrideOn, overrideOn, released), nextBoundary: (20, 10)),
        OverrideCase(label: "before release unblocks everything", requested: (6, 0), cancelled: nil, now: (6, 15),
                     expected: .all(overrideOn), nextBoundary: (6, 30)),
    ]

    @Test(arguments: cases)
    func override(_ c: OverrideCase) {
        let request = OverrideRequest(
            requestedAt: at(2027, 6, 15, c.requested.hour, c.requested.minute),
            cancelledAt: c.cancelled.map { at(2027, 6, 15, $0.hour, $0.minute) }
        )
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, c.now.hour, c.now.minute), overrides: [request]))
        #expect(Expected(plan) == c.expected)
        // A boundary earlier on the clock than `now` falls on the next calendar day.
        let rollsOver = (c.nextBoundary.hour, c.nextBoundary.minute) < (c.now.hour, c.now.minute)
        let boundaryDay = rollsOver ? 16 : 15
        #expect(plan.nextBoundary == at(2027, 6, boundaryDay, c.nextBoundary.hour, c.nextBoundary.minute))
    }

    @Test func overrideWithPracticeDoneKeepsScheduleReason() {
        let now = at(2027, 6, 15, 12, 20)
        let request = OverrideRequest(requestedAt: at(2027, 6, 15, 12, 0), cancelledAt: nil)
        let plan = BlockPolicy.plan(for: makeInput(now: now, completions: [completionForDay(containing: now)], overrides: [request]))
        #expect(Expected(plan) == .all(released))
        #expect(plan.nextBoundary == at(2027, 6, 15, 12, 30))
    }

    @Test func overrideAcrossTheResetUnblocksEveryGroup() {
        let request = OverrideRequest(requestedAt: at(2027, 6, 16, 3, 50), cancelledAt: nil)
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 16, 4, 5), overrides: [request]))
        #expect(Expected(plan) == .all(overrideOn))
        #expect(plan.nextBoundary == at(2027, 6, 16, 4, 20))
    }

    @Test func expiredOverridesFromEarlierAreIgnoredAmongActiveOnes() {
        let old = OverrideRequest(requestedAt: at(2027, 6, 15, 9, 0), cancelledAt: nil)
        let current = OverrideRequest(requestedAt: at(2027, 6, 15, 21, 0), cancelledAt: nil)
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 21, 20), overrides: [old, current]))
        #expect(Expected(plan) == Expected(overrideOn, overrideOn, released))
        #expect(plan.nextBoundary == at(2027, 6, 15, 21, 30))
    }

    @Test func cancelledAtOrBeforeRequestHasNoEffect() {
        let request = OverrideRequest(requestedAt: at(2027, 6, 15, 10, 0), cancelledAt: at(2027, 6, 15, 10, 0))
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 10, 20), overrides: [request]))
        #expect(plan.feedsAndGames == awaiting)
    }
}
