import FaithModels
import Foundation
import Scripture
import SwiftData

/// One NIV UK chapter kept only until its `Cache-Control` max-age runs out, then deleted.
/// Copyrighted text: display and plain word-matching only, never any model, never logs.
@Model
final class CachedNIVChapter {
    /// "<versionID>:<BOOK>.<chapter>", e.g. "113:JHN.3". One entry per request URL.
    @Attribute(.unique) var key: String = ""
    /// JSON-encoded [Verse].
    var versesData: Data = Data()
    var attribution: String = ""
    var expiresAt: Date = Date.distantPast

    init(key: String, versesData: Data, attribution: String, expiresAt: Date) {
        self.key = key
        self.versesData = versesData
        self.attribution = attribution
        self.expiresAt = expiresAt
    }
}

/// Reads and writes the NIV cache. Expired entries are deleted, never served.
@MainActor
enum NIVCache {
    static func key(for reference: PassageReference, versionID: Int = NIVConfiguration.versionID) -> String {
        "\(versionID):\(reference.bookCode).\(reference.chapter)"
    }

    /// The cached chapter if still fresh. Deletes every expired entry first.
    static func fresh(for reference: PassageReference, now: Date, context: ModelContext) -> NIVChapter? {
        purgeExpired(now: now, context: context)
        let key = key(for: reference)
        let descriptor = FetchDescriptor<CachedNIVChapter>(predicate: #Predicate { $0.key == key })
        guard
            let entry = try? context.fetch(descriptor).first,
            HTTPCacheLifetime.isFresh(expiresAt: entry.expiresAt, now: now),
            let verses = try? JSONDecoder().decode([Verse].self, from: entry.versesData),
            !verses.isEmpty
        else { return nil }
        return NIVChapter(
            passage: Passage(reference: reference, translation: .nivUK, verses: verses),
            attribution: entry.attribution,
            expiresAt: entry.expiresAt
        )
    }

    /// Stores a fetched chapter, only if its headers allow it and it has not already expired.
    static func store(_ chapter: NIVChapter, now: Date, context: ModelContext) {
        guard
            let expiresAt = chapter.expiresAt,
            HTTPCacheLifetime.isFresh(expiresAt: expiresAt, now: now),
            let data = try? JSONEncoder().encode(chapter.passage.verses)
        else { return }
        let key = key(for: chapter.passage.reference)
        let descriptor = FetchDescriptor<CachedNIVChapter>(predicate: #Predicate { $0.key == key })
        if let existing = try? context.fetch(descriptor).first {
            context.delete(existing)
        }
        context.insert(CachedNIVChapter(key: key, versesData: data, attribution: chapter.attribution, expiresAt: expiresAt))
        // A failed save only loses the cache; the chapter is still shown from memory.
        try? context.save()
    }

    /// Deletes every entry whose max-age has run out.
    static func purgeExpired(now: Date, context: ModelContext) {
        let descriptor = FetchDescriptor<CachedNIVChapter>(predicate: #Predicate { $0.expiresAt <= now })
        guard let expired = try? context.fetch(descriptor), !expired.isEmpty else { return }
        for entry in expired { context.delete(entry) }
        try? context.save()
    }
}

/// Gets today's NIV UK chapter: the fresh cache first, then the network. Nil means show the BSB.
@MainActor
enum NIVLoader {
    static func load(_ reference: PassageReference, context: ModelContext) async -> NIVChapter? {
        if let cached = NIVCache.fresh(for: reference, now: Date(), context: context) { return cached }
        guard let appKey = NIVConfiguration.appKey else { return nil }
        do {
            let chapter = try await NIVClient(appKey: appKey).chapter(reference)
            NIVCache.store(chapter, now: Date(), context: context)
            return chapter
        } catch {
            // Offline, timeout, rate limit, unlicensed version or odd markup: the BSB is shown instead.
            return nil
        }
    }
}
