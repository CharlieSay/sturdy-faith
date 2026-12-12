import FaithModels
import Foundation
import Testing
@testable import Scripture

@Suite("Cache-Control lifetime")
struct HTTPCacheLifetimeTests {
    static let received = Date(timeIntervalSince1970: 1_000_000)

    @Test("Expiry from headers", arguments: [
        (200, "public, max-age=86400", nil, 86400),
        (200, "max-age=600", "100", 500),
        (200, "private, max-age=60", nil, 60),
        (200, "public, max-age=\"120\"", nil, 120),
        (200, "MAX-AGE=30", nil, 30),
        (200, "max-age=60", "60", nil),
        (200, "max-age=60", "500", nil),
        (200, "max-age=0", nil, nil),
        (200, "public", nil, nil),
        (200, nil, nil, nil),
        (200, "no-store, max-age=600", nil, nil),
        (200, "no-cache, max-age=600", nil, nil),
        (200, "max-age=abc", nil, nil),
        (304, "max-age=600", nil, nil),
        (404, "max-age=600", nil, nil),
        (503, "max-age=600", nil, nil),
    ] as [(Int, String?, String?, Int?)])
    func expiry(status: Int, cacheControl: String?, age: String?, seconds: Int?) {
        let expiry = HTTPCacheLifetime.expiry(
            statusCode: status, cacheControl: cacheControl, age: age, receivedAt: Self.received
        )
        #expect(expiry == seconds.map { Self.received.addingTimeInterval(TimeInterval($0)) })
    }

    @Test("Not served at or after expiry", arguments: [
        (-1, true), (0, false), (1, false),
    ])
    func freshness(offset: Int, fresh: Bool) {
        let expiresAt = Self.received.addingTimeInterval(600)
        #expect(HTTPCacheLifetime.isFresh(expiresAt: expiresAt, now: expiresAt.addingTimeInterval(TimeInterval(offset))) == fresh)
    }
}

@Suite("YouVersion chapter HTML")
struct YouVersionChapterTests {
    @Test("Verses split at markers, labels removed") func basic() {
        let html = """
        <div><div class="p"><span class="yv-v" v="1"></span><span class="yv-vlbl">1</span>First &amp; \
        <span class="nd">Lord</span>,</div><div class="q1">still one.</div>\
        <div class="p"><span class="yv-v" v="2"></span><span class="yv-vlbl">2</span>Second&#8217;s &lt;end&gt;.</div></div>
        """
        #expect(YouVersionChapter.verses(fromHTML: html) == [
            Verse(number: 1, text: "First & Lord, still one."),
            Verse(number: 2, text: "Second\u{2019}s <end>."),
        ])
    }

    @Test("Attribute order, extra classes and whitespace") func variants() {
        let html = """
        <div class="pi">
          <span v="7" class="yv-v x"></span>
          <span class="yv-vlbl">7</span>
          Seventh&nbsp;verse.
        </div>
        """
        #expect(YouVersionChapter.verses(fromHTML: html) == [Verse(number: 7, text: "Seventh verse.")])
    }

    @Test("A repeated marker joins into one verse") func repeated() {
        let html = #"<span class="yv-v" v="3"></span>A<span class="yv-v" v="3"></span>B"#
        #expect(YouVersionChapter.verses(fromHTML: html) == [Verse(number: 3, text: "A B")])
    }

    @Test("No markers gives no verses", arguments: ["", "<div>Plain text</div>", "In the beginning"])
    func noMarkers(html: String) {
        #expect(YouVersionChapter.verses(fromHTML: html).isEmpty)
    }

    @Test("A body over the size cap gives no verses") func oversized() {
        let verse = #"<span class="yv-v" v="1"></span>In the beginning. "#
        let padding = String(repeating: "a", count: YouVersionChapter.maxResponseBytes)
        #expect(YouVersionChapter.verses(fromHTML: verse + padding).isEmpty)
        #expect(YouVersionChapter.verses(fromHTML: verse).count == 1)
    }

    @Test("Unclosed tags are left alone, not scanned to the end") func unclosedTags() {
        let html = #"<span class="yv-v" v="1"></span>Light "# + String(repeating: "<", count: 20_000) + " end"
        let verses = YouVersionChapter.verses(fromHTML: html)
        #expect(verses.count == 1)
        #expect(verses.first?.text.hasPrefix("Light <") == true)
    }

    @Test("Entities", arguments: [
        ("&ldquo;Hi&rdquo; &mdash; ok&hellip;", "\u{201C}Hi\u{201D} \u{2014} ok\u{2026}"),
        ("&#x2019;&#39;", "\u{2019}'"),
        ("&unknown; &", "&unknown; &"),
    ])
    func entities(input: String, expected: String) {
        #expect(YouVersionChapter.decodeEntities(input) == expected)
    }
}
