import Foundation
import Study
import SwiftData

/// A lesson Charlie ticked by hand. Self-reported: nothing is read from TheosU.
@Model
final class LessonTick {
    #Unique<LessonTick>([\.courseID, \.lessonNumber])

    var courseID: String
    var lessonNumber: Int
    var tickedAt: Date

    init(courseID: String, lessonNumber: Int, tickedAt: Date) {
        self.courseID = courseID
        self.lessonNumber = lessonNumber
        self.tickedAt = tickedAt
    }
}

/// One study session and Charlie's four answers afterwards.
/// Private content: never log, notify or send any answer anywhere. Separate from PracticeRecord:
/// study never counts towards the daily practice (story 52).
@Model
final class StudySessionRecord {
    var courseID: String
    /// The lesson that was next when the session started. Nil once every lesson is ticked.
    var lessonNumber: Int?
    var startedAt: Date
    var durationSeconds: Int
    var savedAt: Date
    var mainClaim: String
    var supportingScripture: String
    var stillQuestion: String
    var willApply: String

    init(courseID: String, lessonNumber: Int?, startedAt: Date, durationSeconds: Int, savedAt: Date, answers: SessionAnswers) {
        self.courseID = courseID
        self.lessonNumber = lessonNumber
        self.startedAt = startedAt
        self.durationSeconds = durationSeconds
        self.savedAt = savedAt
        self.mainClaim = answers.mainClaim
        self.supportingScripture = answers.supportingScripture
        self.stillQuestion = answers.stillQuestion
        self.willApply = answers.willApply
    }

    /// A plain value copy for the Study package (recall questions).
    var note: StudyNote {
        StudyNote(
            id: "\(courseID)-\(startedAt.timeIntervalSince1970)",
            lessonNumber: lessonNumber,
            writtenAt: savedAt,
            mainClaim: mainClaim,
            supportingScripture: supportingScripture,
            stillQuestion: stillQuestion,
            willApply: willApply
        )
    }
}

/// The four prompts' answers while they are being written.
struct SessionAnswers: Equatable, Sendable {
    var mainClaim = ""
    var supportingScripture = ""
    var stillQuestion = ""
    var willApply = ""
}

extension LessonTick {
    /// Ticks a lesson if it isn't ticked already. Returns whether a tick was added.
    @MainActor
    @discardableResult
    static func tick(_ lesson: Int, course: StudyCourse, at now: Date, in context: ModelContext) throws -> Bool {
        let courseID = course.id
        let descriptor = FetchDescriptor<LessonTick>(
            predicate: #Predicate { $0.courseID == courseID && $0.lessonNumber == lesson }
        )
        guard try context.fetch(descriptor).isEmpty else { return false }
        context.insert(LessonTick(courseID: courseID, lessonNumber: lesson, tickedAt: now))
        return true
    }
}
