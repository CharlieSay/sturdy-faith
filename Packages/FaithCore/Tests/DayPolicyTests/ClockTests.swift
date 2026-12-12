import Foundation
import Testing
import FaithModels
@testable import DayPolicy

@Suite("Day Policy: clocks, zones and authorisation")
struct ClockTests {
    struct ZoneCase: Sendable, CustomTestStringConvertible {
        let zoneID: String
        let expected: Expected
        /// Expected next boundary, in UTC.
        let nextBoundaryUTC: (day: Int, hour: Int, minute: Int)
        let practiceDay: Int
        var testDescription: String { zoneID }
    }

    // Same instant, 2027-06-15 07:00 UTC, read in different zones. No practice done.
    static let morningZoneCases: [ZoneCase] = [
        ZoneCase(zoneID: "Europe/London", expected: .all(beforeRelease), nextBoundaryUTC: (15, 7, 30), practiceDay: 15),
        ZoneCase(zoneID: "Europe/Berlin", expected: Expected(awaiting, released, released),
                 nextBoundaryUTC: (15, 18, 0), practiceDay: 15),
        ZoneCase(zoneID: "America/New_York", expected: Expected(evening, evening, released),
                 nextBoundaryUTC: (15, 8, 0), practiceDay: 14),
        ZoneCase(zoneID: "Asia/Tokyo", expected: Expected(awaiting, released, released),
                 nextBoundaryUTC: (15, 11, 0), practiceDay: 15),
    ]

    @Test(arguments: morningZoneCases)
    func sameInstantDifferentZone(_ c: ZoneCase) {
        let zone = TimeZone(identifier: c.zoneID)!
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 7, 0, in: utc), zone: zone))
        #expect(Expected(plan) == c.expected)
        #expect(plan.practiceDay == PracticeDay(year: 2027, month: 6, day: c.practiceDay))
        #expect(plan.nextBoundary == at(2027, 6, c.nextBoundaryUTC.day, c.nextBoundaryUTC.hour, c.nextBoundaryUTC.minute, in: utc))
    }

    @Test func zoneChangeMidDayKeepsTheDaysCompletion() {
        // Practice done in London at 09:00 BST on 2027-06-15, then the phone moves to New York.
        let completion = PracticeCompletion(
            practiceDay: PracticeDay(year: 2027, month: 6, day: 15),
            completedAt: at(2027, 6, 15, 9, 0)
        )
        let newYork = TimeZone(identifier: "America/New_York")!
        let later = at(2027, 6, 15, 12, 0, in: newYork)
        let plan = BlockPolicy.plan(for: makeInput(now: later, zone: newYork, completions: [completion]))
        #expect(Expected(plan) == .all(released))
        #expect(plan.nextBoundary == at(2027, 6, 15, 20, 0, in: newYork))
    }

    struct DSTCase: Sendable, CustomTestStringConvertible {
        let label: String
        /// Evaluation instant in UTC: (month, day, hour, minute).
        let nowUTC: (month: Int, day: Int, hour: Int, minute: Int)
        let expected: Expected
        let nextBoundaryUTC: (month: Int, day: Int, hour: Int, minute: Int)
        var testDescription: String { label }
    }

    // London 2027: clocks go forward 01:00 GMT -> 02:00 BST on 28 Mar, back 02:00 BST -> 01:00 GMT on 31 Oct.
    static let dstCases: [DSTCase] = [
        DSTCase(label: "Mar: 21:00 GMT the night before, reset is 6h away", nowUTC: (3, 27, 21, 0),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (3, 28, 3, 0)),
        DSTCase(label: "Mar: 00:30 GMT before the jump", nowUTC: (3, 28, 0, 30),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (3, 28, 3, 0)),
        DSTCase(label: "Mar: 03:59 BST", nowUTC: (3, 28, 2, 59),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (3, 28, 3, 0)),
        DSTCase(label: "Mar: 04:00 BST", nowUTC: (3, 28, 3, 0),
                expected: .all(beforeRelease), nextBoundaryUTC: (3, 28, 7, 30)),
        DSTCase(label: "Mar: 08:29 BST", nowUTC: (3, 28, 7, 29),
                expected: .all(beforeRelease), nextBoundaryUTC: (3, 28, 7, 30)),
        DSTCase(label: "Mar: 08:30 BST", nowUTC: (3, 28, 7, 30),
                expected: Expected(awaiting, released, released), nextBoundaryUTC: (3, 28, 19, 0)),
        DSTCase(label: "Mar: 20:00 BST", nowUTC: (3, 28, 19, 0),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (3, 29, 3, 0)),
        DSTCase(label: "Oct: 21:00 BST the night before, reset is 8h away", nowUTC: (10, 30, 20, 0),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (10, 31, 4, 0)),
        DSTCase(label: "Oct: 01:30 BST, first pass", nowUTC: (10, 31, 0, 30),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (10, 31, 4, 0)),
        DSTCase(label: "Oct: 01:30 GMT, repeated hour", nowUTC: (10, 31, 1, 30),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (10, 31, 4, 0)),
        DSTCase(label: "Oct: 03:59 GMT", nowUTC: (10, 31, 3, 59),
                expected: Expected(evening, evening, released), nextBoundaryUTC: (10, 31, 4, 0)),
        DSTCase(label: "Oct: 04:00 GMT", nowUTC: (10, 31, 4, 0),
                expected: .all(beforeRelease), nextBoundaryUTC: (10, 31, 8, 30)),
        DSTCase(label: "Oct: 08:30 GMT", nowUTC: (10, 31, 8, 30),
                expected: Expected(awaiting, released, released), nextBoundaryUTC: (10, 31, 20, 0)),
        DSTCase(label: "Oct: 19:59 GMT", nowUTC: (10, 31, 19, 59),
                expected: Expected(awaiting, released, released), nextBoundaryUTC: (10, 31, 20, 0)),
    ]

    @Test(arguments: dstCases)
    func ukDaylightSaving(_ c: DSTCase) {
        let now = at(2027, c.nowUTC.month, c.nowUTC.day, c.nowUTC.hour, c.nowUTC.minute, in: utc)
        let plan = BlockPolicy.plan(for: makeInput(now: now))
        #expect(Expected(plan) == c.expected)
        let next = c.nextBoundaryUTC
        #expect(plan.nextBoundary == at(2027, next.month, next.day, next.hour, next.minute, in: utc))
    }

    @Test(arguments: [ScreenTimeAuthorisation.notDetermined, .denied])
    func authorisationMissingTurnsProtectionOffButStillPlans(_ status: ScreenTimeAuthorisation) {
        let now = at(2027, 6, 15, 10, 0)
        let approved = BlockPolicy.plan(for: makeInput(now: now, authorisation: .approved))
        let revoked = BlockPolicy.plan(for: makeInput(now: now, authorisation: status))
        #expect(!approved.protectionOff)
        #expect(revoked.protectionOff)
        #expect(Expected(revoked) == Expected(approved))
        #expect(revoked.nextBoundary == approved.nextBoundary)
    }

    struct NextBoundaryCase: Sendable, CustomTestStringConvertible {
        let now: (day: Int, hour: Int, minute: Int)
        let next: (day: Int, hour: Int, minute: Int)
        var testDescription: String { String(format: "%02d %02d:%02d", now.day, now.hour, now.minute) }
    }

    static let nextBoundaryCases: [NextBoundaryCase] = [
        NextBoundaryCase(now: (15, 0, 0), next: (15, 4, 0)),
        NextBoundaryCase(now: (15, 3, 59), next: (15, 4, 0)),
        NextBoundaryCase(now: (15, 4, 0), next: (15, 8, 30)),
        NextBoundaryCase(now: (15, 8, 29), next: (15, 8, 30)),
        NextBoundaryCase(now: (15, 8, 30), next: (15, 20, 0)),
        NextBoundaryCase(now: (15, 12, 0), next: (15, 20, 0)),
        NextBoundaryCase(now: (15, 19, 59), next: (15, 20, 0)),
        NextBoundaryCase(now: (15, 20, 0), next: (16, 4, 0)),
        NextBoundaryCase(now: (15, 23, 59), next: (16, 4, 0)),
    ]

    @Test(arguments: nextBoundaryCases)
    func nextBoundary(_ c: NextBoundaryCase) {
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, c.now.day, c.now.hour, c.now.minute)))
        #expect(plan.nextBoundary == at(2027, 6, c.next.day, c.next.hour, c.next.minute))
    }

    @Test func nextBoundaryIsAlwaysInTheFuture() {
        let start = at(2027, 3, 27, 0, 0)
        for step in 0..<(5 * 24 * 4) {
            let now = start.addingTimeInterval(Double(step) * 15 * 60)
            let plan = BlockPolicy.plan(for: makeInput(now: now))
            // Longest gap between boundaries is 08:30 to 20:00.
            #expect(plan.nextBoundary > now)
            #expect(plan.nextBoundary.timeIntervalSince(now) <= 11.5 * 3600)
        }
    }
}
