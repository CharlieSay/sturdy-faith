import Foundation
@testable import Study

// Shared helpers for the Study tests.

let london = TimeZone(identifier: "Europe/London")!
let newYork = TimeZone(identifier: "America/New_York")!

/// Parses an ISO 8601 instant such as "2026-12-10T09:00:00Z".
func instant(_ iso: String) -> Date {
    do {
        return try Date(iso, strategy: .iso8601)
    } catch {
        preconditionFailure("Bad test instant \(iso)")
    }
}

func note(
    lesson: Int?,
    at iso: String = "2026-12-01T10:00:00Z",
    claim: String = "",
    scripture: String = "",
    question: String = "",
    apply: String = ""
) -> StudyNote {
    StudyNote(
        id: "\(lesson.map(String.init) ?? "none")-\(iso)",
        lessonNumber: lesson,
        writtenAt: instant(iso),
        mainClaim: claim,
        supportingScripture: scripture,
        stillQuestion: question,
        willApply: apply
    )
}
