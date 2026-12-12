import FaithModels
import Foundation
import Scripture
import SwiftData

/// The one place other features get today's passage from.
@MainActor
enum TodaysPassage {
    /// Today's reference from the reading plan (one chapter per practice day; see `Scripture.ReadingPlan`).
    static func reference(for day: PracticeDay, context: ModelContext) throws -> PassageReference {
        let plan = try ReadingPlanRecord.current(in: context)
        return try ReadingPlan.reference(for: ReadingPlan.position(on: day, state: plan.state))
    }

    /// Today's passage in the bundled BSB. The only text any model or question builder may use.
    static func bsb(for day: PracticeDay, context: ModelContext) throws -> Passage {
        try BSB.chapter(try reference(for: day, context: context))
    }

    /// Today's NIV UK text if it is already cached and still allowed. Display and plain
    /// word-matching only: never pass it to any model. Nil when unavailable.
    static func cachedNIV(for day: PracticeDay, context: ModelContext) -> Passage? {
        guard let reference = try? reference(for: day, context: context) else { return nil }
        return NIVCache.fresh(for: reference, now: Date(), context: context)?.passage
    }
}
