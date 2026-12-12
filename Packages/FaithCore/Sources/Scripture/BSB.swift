import FaithModels
import Foundation

/// The bundled Berean Standard Bible (CC0). See `Resources/BSB-NOTICE.md`.
/// The only Bible text any model or question builder may use.
public enum BSB {
    /// Shown under every BSB passage. Wording from the header of the official download.
    public static let attribution = """
        The Holy Bible, Berean Standard Bible, BSB is produced in cooperation with Bible Hub, \
        Discovery Bible, unfoldingWord, Bible Aquifer, OpenBible.com, and the Berean Bible \
        Translation Committee. This text of God's Word has been dedicated to the public domain.
        """

    /// The bundled library, read from the package's resource bundle.
    public static let bundled = BSBLibrary(
        directory: Bundle.module.resourceURL?
            .appending(path: "BSB", directoryHint: .isDirectory)
    )

    /// One chapter from the bundled BSB.
    public static func chapter(_ reference: PassageReference) throws(ScriptureError) -> Passage {
        try bundled.chapter(bookCode: reference.bookCode, chapter: reference.chapter)
    }
}

/// Loads one chapter at a time from per-book files (`<CODE>.tsv`, lines `chapter<TAB>verse<TAB>text`).
/// Only the requested book's file is read; nothing is kept in memory between calls.
public struct BSBLibrary: Sendable {
    let directory: URL?

    public init(directory: URL?) {
        self.directory = directory
    }

    public func chapter(bookCode: String, chapter: Int) throws(ScriptureError) -> Passage {
        guard let book = Canon.book(code: bookCode) else { throw .unknownBook(bookCode) }
        guard book.chapters.contains(chapter) else {
            throw .chapterOutOfRange(bookCode: bookCode, chapter: chapter)
        }
        let verses = try Self.verses(in: try contents(of: book), chapter: chapter, bookCode: bookCode)
        guard !verses.isEmpty else { throw .malformedResource(bookCode: bookCode) }
        return Passage(reference: book.reference(chapter: chapter), translation: .bsb, verses: verses)
    }

    private func contents(of book: BibleBook) throws(ScriptureError) -> String {
        guard
            let url = directory?.appending(path: "\(book.code).tsv", directoryHint: .notDirectory),
            let data = try? Data(contentsOf: url, options: .mappedIfSafe)
        else { throw .resourceMissing(bookCode: book.code) }
        guard let text = String(data: data, encoding: .utf8) else {
            throw .malformedResource(bookCode: book.code)
        }
        return text
    }

    /// Parses the lines for one chapter. Lines are sorted, so parsing stops after the chapter ends.
    static func verses(in contents: String, chapter: Int, bookCode: String) throws(ScriptureError) -> [Verse] {
        let prefix = "\(chapter)\t"
        var verses: [Verse] = []
        for line in contents.split(separator: "\n", omittingEmptySubsequences: true) {
            guard line.hasPrefix(prefix) else {
                if verses.isEmpty { continue } else { break }
            }
            let fields = line.split(separator: "\t", maxSplits: 2, omittingEmptySubsequences: false)
            guard fields.count == 3, let number = Int(fields[1]), !fields[2].isEmpty else {
                throw .malformedResource(bookCode: bookCode)
            }
            verses.append(Verse(number: number, text: String(fields[2])))
        }
        return verses
    }
}
