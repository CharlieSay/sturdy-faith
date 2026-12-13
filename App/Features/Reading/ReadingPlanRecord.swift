import FaithModels
import Foundation
import Scripture
import SwiftData

/// The single stored reading-plan row. The rules live in `Scripture.ReadingPlan`; this only persists its state.
@Model
final class ReadingPlanRecord {
    @Attribute(.unique) var key: String = "current"
    // Matches ReadingPlan.initial (Genesis 1).
    var nextBookCode: String = "GEN"
    var nextChapter: Int = 1
    var lastReadBookCode: String?
    var lastReadChapter: Int?
    var lastReadDayID: String?
    /// When Charlie last picked a book. Nil means the plan is still on its default (Genesis 1).
    var chosenAt: Date?

    init() {}

    static let singletonKey = "current"

    var state: ReadingPlanState {
        ReadingPlanState(next: ReadingPosition(bookCode: nextBookCode, chapter: nextChapter), lastRead: lastRead)
    }

    private var lastRead: ReadingMark? {
        guard let code = lastReadBookCode, let chapter = lastReadChapter, let dayID = lastReadDayID else { return nil }
        return ReadingMark(position: ReadingPosition(bookCode: code, chapter: chapter), dayID: dayID)
    }

    /// Writes a new plan state computed by `ReadingPlan`.
    func store(_ state: ReadingPlanState) {
        nextBookCode = state.next.bookCode
        nextChapter = state.next.chapter
        lastReadBookCode = state.lastRead?.position.bookCode
        lastReadChapter = state.lastRead?.position.chapter
        lastReadDayID = state.lastRead?.dayID
    }
}

extension ReadingPlanRecord {
    /// Fetches the plan, creating the default one if missing.
    @MainActor
    static func current(in context: ModelContext) throws -> ReadingPlanRecord {
        let key = singletonKey
        let descriptor = FetchDescriptor<ReadingPlanRecord>(predicate: #Predicate { $0.key == key })
        if let existing = try context.fetch(descriptor).first { return existing }
        let record = ReadingPlanRecord()
        context.insert(record)
        return record
    }
}

/// Changes to the reading plan made from the Reading screen.
@MainActor
enum ReadingProgress {
    /// Marks `day`'s chapter read on both the practice record and the plan, then saves.
    static func markRead(_ record: PracticeRecord, verse: Int, day: PracticeDay, context: ModelContext, now: Date) throws {
        let plan = try ReadingPlanRecord.current(in: context)
        let position = ReadingPlan.position(on: day, state: plan.state)
        let reference = try ReadingPlan.reference(for: position)
        plan.store(ReadingPlan.markRead(on: day, state: plan.state))
        record.verseNumber = verse
        record.readReference = reference.description
        record.readAt = now
        try record.save(at: now, in: context)
    }

    /// Starts `bookCode` at `chapter`, then saves. Once `record`'s passage has been read or its
    /// questions or response have passed, that day keeps its chapter and the change starts tomorrow.
    static func choose(
        bookCode: String,
        chapter: Int,
        for record: PracticeRecord,
        day: PracticeDay,
        context: ModelContext,
        now: Date
    ) throws {
        let plan = try ReadingPlanRecord.current(in: context)
        let keeping = record.pinsPassage ? day : nil
        plan.store(try ReadingPlan.choose(bookCode: bookCode, chapter: chapter, state: plan.state, keeping: keeping))
        plan.chosenAt = now
        try context.save()
    }
}
