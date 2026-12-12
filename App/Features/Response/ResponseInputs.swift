import FaithModels
import NaturalLanguage
import OSLog
import PracticeGate
import SwiftData

/// Gathers what the Practice Gate needs to check today's response.
@MainActor
enum ResponseInputs {
    private static let log = Logger(subsystem: "com.charliesay.faith", category: "response")

    enum Failure: Error {
        case unknownDay
        case passageUnavailable
    }

    /// Today's BSB, cached NIV (plain word matching only) and the last 14 days' accepted responses.
    static func context(for record: PracticeRecord, in context: ModelContext) throws(Failure) -> ResponseContext {
        guard let today = RecordDay.parse(record.dayID) else { throw .unknownDay }
        let bsb: Passage
        do {
            bsb = try TodaysPassage.bsb(for: today, context: context)
        } catch {
            throw .passageUnavailable
        }
        return ResponseContext(
            today: today,
            bsb: bsb,
            niv: TodaysPassage.cachedNIV(for: today, context: context),
            recent: recentResponses(before: today, in: context)
        )
    }

    /// Accepted responses from the look-back window. A failed fetch means no history,
    /// which only makes the check more lenient for one day; it's logged without content.
    private static func recentResponses(before today: PracticeDay, in context: ModelContext) -> [PastResponse] {
        let lower = today.adding(days: -ResponseRules.standard.lookbackDays, in: PracticeClock.timeZone).id
        let descriptor = FetchDescriptor<PracticeRecord>(predicate: #Predicate { $0.responseAcceptedAt != nil })
        let records: [PracticeRecord]
        do {
            records = try context.fetch(descriptor)
        } catch {
            log.error("Couldn't read recent responses")
            return []
        }
        return records.compactMap { past in
            guard past.dayID >= lower, past.dayID < today.id,
                  let text = past.responseText,
                  let day = RecordDay.parse(past.dayID)
            else { return nil }
            return PastResponse(day: day, text: text)
        }
    }
}

/// Sentence-embedding similarity for near-duplicate responses. Runs on the phone; Charlie's
/// own responses only, never NIV text (spec). Nil when English embeddings aren't available.
enum EmbeddingSimilarity {
    static func make() -> SemanticSimilarity? {
        guard let embedding = NLEmbedding.sentenceEmbedding(for: .english) else { return nil }
        return { lhs, rhs in
            // Cosine distance runs 0 (same direction) to 2 (opposite).
            let distance = embedding.distance(between: lhs, and: rhs, distanceType: .cosine)
            guard distance.isFinite else { return nil }
            return min(max(1 - distance, 0), 1)
        }
    }
}
