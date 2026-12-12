import Foundation
import Testing
import FaithModels
@testable import DayPolicy

// Shared fixtures for the Day Policy tests. Plain values only, no mocks.

let london = TimeZone(identifier: "Europe/London")!
let utc = TimeZone(identifier: "UTC")!

/// A wall-clock instant in `zone`. Avoid ambiguous wall times (the repeated hour in October).
func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, in zone: TimeZone = london) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    let parts = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)
    return calendar.date(from: parts)!
}

/// A completion for the practice day that contains `now`, done one minute after its reset.
func completionForDay(containing now: Date, in zone: TimeZone = london) -> PracticeCompletion {
    let day = PracticeDay.containing(now, in: zone)
    return PracticeCompletion(practiceDay: day, completedAt: day.start(in: zone).addingTimeInterval(60))
}

func makeInput(
    now: Date,
    zone: TimeZone = london,
    completions: [PracticeCompletion] = [],
    overrides: [OverrideRequest] = [],
    authorisation: ScreenTimeAuthorisation = .approved
) -> PolicyInput {
    PolicyInput(
        now: now,
        timeZone: zone,
        schedule: .standard,
        completions: completions,
        overrides: overrides,
        authorisation: authorisation
    )
}

/// Expected statuses for feeds+games, Slack and WhatsApp, in that order.
struct Expected: Sendable, Equatable, CustomStringConvertible {
    let feeds: GroupStatus
    let slack: GroupStatus
    let whatsApp: GroupStatus

    init(_ feeds: GroupStatus, _ slack: GroupStatus, _ whatsApp: GroupStatus) {
        self.feeds = feeds
        self.slack = slack
        self.whatsApp = whatsApp
    }

    init(_ plan: BlockPlan) {
        self.init(plan.feedsAndGames, plan.slack, plan.whatsApp)
    }

    static func all(_ status: GroupStatus) -> Expected { Expected(status, status, status) }

    var description: String { "feeds=\(feeds) slack=\(slack) whatsApp=\(whatsApp)" }
}

let released = GroupStatus.unblocked(.released)
let overrideOn = GroupStatus.unblocked(.overrideActive)
let beforeRelease = GroupStatus.blocked(.beforeRelease)
let awaiting = GroupStatus.blocked(.awaitingPractice)
let evening = GroupStatus.blocked(.evening)

@Suite("Day Policy: plan shape")
struct PlanShapeTests {
    @Test func statusLookupMatchesNamedFields() {
        let plan = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 10, 0)))
        #expect(plan.status(of: .feedsAndGames) == plan.feedsAndGames)
        #expect(plan.status(of: .slack) == plan.slack)
        #expect(plan.status(of: .whatsApp) == plan.whatsApp)
        #expect(BlockGroup.allCases.count == 3)
    }

    @Test func isBlockedReflectsStatus() {
        #expect(awaiting.isBlocked)
        #expect(!released.isBlocked)
        #expect(!overrideOn.isBlocked)
    }

    @Test func reportsThePracticeDayContainingNow() {
        let early = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 3, 59)))
        let late = BlockPolicy.plan(for: makeInput(now: at(2027, 6, 15, 4, 0)))
        #expect(early.practiceDay == PracticeDay(year: 2027, month: 6, day: 14))
        #expect(late.practiceDay == PracticeDay(year: 2027, month: 6, day: 15))
    }
}
