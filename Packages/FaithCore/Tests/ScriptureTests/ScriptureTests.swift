import FaithModels
import Foundation
import Testing
@testable import Scripture

// MARK: - Canon

@Suite("Canon")
struct CanonTests {
    @Test("66 books with unique codes, 1,189 chapters")
    func shape() {
        #expect(Canon.books.count == 66)
        #expect(Set(Canon.books.map(\.code)).count == 66)
        #expect(Canon.books.reduce(0) { $0 + $1.chapterCount } == 1189)
        #expect(Canon.books.filter { $0.testament == .old }.count == 39)
    }

    @Test("Book after", arguments: [
        ("GEN", "EXO"), ("MAL", "MAT"), ("JHN", "ACT"), ("JUD", "REV"), ("REV", "GEN"),
    ])
    func bookAfter(code: String, expected: String) {
        #expect(Canon.book(after: code)?.code == expected)
    }

    @Test("Unknown code") func unknown() {
        #expect(Canon.book(code: "XYZ") == nil)
        #expect(Canon.book(after: "XYZ") == nil)
    }

    @Test("Psalms reads as Psalm in a reference") func psalm() throws {
        let book = try #require(Canon.book(code: "PSA"))
        #expect(book.reference(chapter: 23).description == "Psalm 23")
    }
}

// MARK: - Bundled BSB

@Suite("Bundled BSB")
struct BSBTests {
    @Test("Every book's bundled chapter count matches the canon", arguments: Canon.books)
    func chapterCounts(book: BibleBook) throws {
        let last = try BSB.bundled.chapter(bookCode: book.code, chapter: book.chapterCount)
        #expect(!last.verses.isEmpty)
        #expect(throws: ScriptureError.chapterOutOfRange(bookCode: book.code, chapter: book.chapterCount + 1)) {
            try BSB.bundled.chapter(bookCode: book.code, chapter: book.chapterCount + 1)
        }
    }

    @Test("Known chapters", arguments: [
        ("GEN", 1, 31, "In the beginning God created the heavens and the earth."),
        ("JHN", 3, 36, nil),
        ("PSA", 117, 2, nil),
        ("REV", 22, 21, "The grace of the Lord Jesus be with all the saints. Amen."),
    ] as [(String, Int, Int, String?)])
    func knownChapters(code: String, chapter: Int, verseCount: Int, firstOrLast: String?) throws {
        let passage = try BSB.bundled.chapter(bookCode: code, chapter: chapter)
        #expect(passage.translation == .bsb)
        #expect(passage.reference.chapter == chapter)
        #expect(passage.verses.count == verseCount)
        #expect(passage.verses.map(\.number) == Array(1...verseCount))
        if let firstOrLast {
            let endpoints = [passage.verses.first?.text, passage.verses.last?.text]
            #expect(endpoints.contains(firstOrLast))
        }
    }

    @Test("Verses the BSB omits are skipped, not blank") func omittedVerse() throws {
        let passage = try BSB.chapter(PassageReference(bookCode: "JHN", bookName: "John", chapter: 5))
        #expect(!passage.verses.map(\.number).contains(4))
        #expect(passage.verses.allSatisfy { !$0.text.isEmpty })
    }

    @Test("Errors") func errors() {
        #expect(throws: ScriptureError.unknownBook("XYZ")) { try BSB.bundled.chapter(bookCode: "XYZ", chapter: 1) }
        #expect(throws: ScriptureError.chapterOutOfRange(bookCode: "GEN", chapter: 0)) {
            try BSB.bundled.chapter(bookCode: "GEN", chapter: 0)
        }
        let missing = BSBLibrary(directory: URL(filePath: "/nonexistent"))
        #expect(throws: ScriptureError.resourceMissing(bookCode: "GEN")) {
            try missing.chapter(bookCode: "GEN", chapter: 1)
        }
    }

    @Test("Parser stops at the next chapter and rejects bad lines") func parser() throws {
        let contents = "1\t1\tA\n1\t2\tB\n2\t1\tC\n"
        let verses = try BSBLibrary.verses(in: contents, chapter: 1, bookCode: "TST")
        #expect(verses == [Verse(number: 1, text: "A"), Verse(number: 2, text: "B")])
        #expect(throws: ScriptureError.malformedResource(bookCode: "TST")) {
            try BSBLibrary.verses(in: "1\tx\tA\n", chapter: 1, bookCode: "TST")
        }
    }
}
