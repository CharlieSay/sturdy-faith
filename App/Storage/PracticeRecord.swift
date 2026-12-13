import Foundation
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
    /// Voice activity is informational. Five elapsed minutes count.
    var voicedSeconds: Int = 0
    var prayerPassedAt: Date?

    var verseNumber: Int?
    var passageLabel: String? {
        guard let readReference else { return nil }
        return verseNumber.map { "\(readReference):\($0)" } ?? readReference
    }

    // Retained for compatibility with days saved before the quiz was retired.
    var questionsData: Data?
    var questionsReference: String?
    var questionsPassedAt: Date?

    var responseText: String?
    var responseAcceptedAt: Date?

    var completedAt: Date?

    init(dayID: String) {
        self.dayID = dayID
    }

    var stepsDone: Int {
        [readAt, prayerPassedAt, responseAcceptedAt].compactMap { $0 }.count
    }

    /// Once the day's passage has been read or answered on, changing book waits until tomorrow.
    var pinsPassage: Bool {
        readAt != nil || questionsPassedAt != nil || responseAcceptedAt != nil
    }

    /// Marks the day complete the first time all three steps have passed.
    func completeIfReady(at now: Date) {
        guard completedAt == nil, stepsDone == 3 else { return }
        completedAt = now
    }

    /// Keep the reading plan and the day's entry in one transaction.
    @MainActor
    func save(at now: Date, in context: ModelContext) throws {
        completeIfReady(at: now)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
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
