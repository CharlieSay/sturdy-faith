import Foundation
import OSLog
import SwiftData

/// One row per practice day (04:00 to 04:00). Steps can be finished at different times.
/// Holds private content (the response). Never log or notify any field's value.
@Model
final class PracticeRecord {
    @Attribute(.unique) var dayID: String

    var readAt: Date?
    /// e.g. "John 3". The passage read that day.
    var readReference: String?

    var prayerElapsedSeconds: Int = 0
    /// Evidence only (D10). Not a gate.
    var voicedSeconds: Int = 0
    var prayerPassedAt: Date?

    /// JSON-encoded [Question]. Generated once per practice day, then reused while the passage holds.
    var questionsData: Data?
    /// The passage `questionsData` was built from, e.g. "John 3". Questions for another passage are rebuilt.
    var questionsReference: String?
    var questionsPassedAt: Date?

    var responseText: String?
    var responseAcceptedAt: Date?

    var completedAt: Date?

    init(dayID: String) {
        self.dayID = dayID
    }

    var stepsDone: Int {
        [readAt, prayerPassedAt, questionsPassedAt, responseAcceptedAt].compactMap { $0 }.count
    }

    /// Once the day's passage has been read or answered on, changing book waits until tomorrow.
    var pinsPassage: Bool {
        readAt != nil || questionsPassedAt != nil || responseAcceptedAt != nil
    }

    /// Marks the day complete the first time all four steps have passed.
    func completeIfReady(at now: Date) {
        guard completedAt == nil, stepsDone == 4 else { return }
        completedAt = now
    }
}

/// A step that has just passed, with what it records.
enum PracticeStep {
    /// `reference` is the passage read, e.g. "John 3".
    case read(reference: String)
    case prayer
    case questions
    /// `text` is private content: never log it.
    case response(text: String)

    /// For log lines. Never includes content.
    var name: String {
        switch self {
        case .read: "read"
        case .prayer: "prayer"
        case .questions: "questions"
        case .response: "response"
        }
    }
}

extension PracticeRecord {
    private static let log = Logger(subsystem: "com.charliesay.faith", category: "practice")

    /// Records a passed step, marks the day complete if all four have now passed, and saves at once,
    /// so a kill before autosave can't lose it. On failure every unsaved change in `context` is rolled
    /// back (nothing half-saved shows as done) and the error is rethrown for the caller to show.
    @MainActor
    func pass(_ step: PracticeStep, at now: Date, in context: ModelContext) throws {
        apply(step, at: now)
        completeIfReady(at: now)
        do {
            try context.save()
        } catch {
            context.rollback()
            // Step name and error type only: never content.
            Self.log.error("Couldn't save the \(step.name, privacy: .public) step (\(String(describing: type(of: error)), privacy: .public))")
            throw error
        }
    }

    private func apply(_ step: PracticeStep, at now: Date) {
        switch step {
        case .read(let reference):
            if readAt == nil { readAt = now }
            readReference = reference
        case .prayer:
            if prayerPassedAt == nil { prayerPassedAt = now }
        case .questions:
            if questionsPassedAt == nil { questionsPassedAt = now }
        case .response(let text):
            responseText = text
            responseAcceptedAt = now
        }
    }

    /// Fetches the record for `dayID`, creating and saving it if missing.
    @MainActor
    static func forDay(_ dayID: String, in context: ModelContext) throws -> PracticeRecord {
        let descriptor = FetchDescriptor<PracticeRecord>(predicate: #Predicate { $0.dayID == dayID })
        if let existing = try context.fetch(descriptor).first { return existing }
        let record = PracticeRecord(dayID: dayID)
        context.insert(record)
        do {
            try context.save()
        } catch {
            // Undo only this insert; leave any other pending change alone.
            context.delete(record)
            throw error
        }
        return record
    }
}
