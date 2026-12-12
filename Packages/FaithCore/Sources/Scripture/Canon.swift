import Foundation

public enum Testament: String, Hashable, Sendable, Codable {
    case old
    case new
}

/// One book of the 66-book Protestant canon, in English versification (Malachi has 4 chapters).
public struct BibleBook: Hashable, Sendable, Identifiable {
    /// USFM book code, e.g. "GEN", "JHN". Also the bundled BSB file name.
    public let code: String
    /// Display name in lists, e.g. "Psalms".
    public let name: String
    /// Name used in a chapter reference, e.g. "Psalm" in "Psalm 23".
    public let referenceName: String
    public let chapterCount: Int
    public let testament: Testament

    public var id: String { code }

    init(_ code: String, _ name: String, _ chapterCount: Int, _ testament: Testament, referenceName: String? = nil) {
        self.code = code
        self.name = name
        self.referenceName = referenceName ?? name
        self.chapterCount = chapterCount
        self.testament = testament
    }

    public var chapters: ClosedRange<Int> { 1...chapterCount }
}

/// The canonical book order. The reading plan rolls from one book into the next in this order.
public enum Canon {
    public static let books: [BibleBook] = oldTestament + newTestament

    public static func book(code: String) -> BibleBook? {
        index[code].map { books[$0] }
    }

    /// The book after `code` in canonical order. Revelation wraps round to Genesis.
    public static func book(after code: String) -> BibleBook? {
        guard let position = index[code] else { return nil }
        return books[(position + 1) % books.count]
    }

    private static let index: [String: Int] = Dictionary(
        uniqueKeysWithValues: books.enumerated().map { ($1.code, $0) }
    )

    private static let oldTestament: [BibleBook] = [
        BibleBook("GEN", "Genesis", 50, .old), BibleBook("EXO", "Exodus", 40, .old),
        BibleBook("LEV", "Leviticus", 27, .old), BibleBook("NUM", "Numbers", 36, .old),
        BibleBook("DEU", "Deuteronomy", 34, .old), BibleBook("JOS", "Joshua", 24, .old),
        BibleBook("JDG", "Judges", 21, .old), BibleBook("RUT", "Ruth", 4, .old),
        BibleBook("1SA", "1 Samuel", 31, .old), BibleBook("2SA", "2 Samuel", 24, .old),
        BibleBook("1KI", "1 Kings", 22, .old), BibleBook("2KI", "2 Kings", 25, .old),
        BibleBook("1CH", "1 Chronicles", 29, .old), BibleBook("2CH", "2 Chronicles", 36, .old),
        BibleBook("EZR", "Ezra", 10, .old), BibleBook("NEH", "Nehemiah", 13, .old),
        BibleBook("EST", "Esther", 10, .old), BibleBook("JOB", "Job", 42, .old),
        BibleBook("PSA", "Psalms", 150, .old, referenceName: "Psalm"), BibleBook("PRO", "Proverbs", 31, .old),
        BibleBook("ECC", "Ecclesiastes", 12, .old), BibleBook("SNG", "Song of Solomon", 8, .old),
        BibleBook("ISA", "Isaiah", 66, .old), BibleBook("JER", "Jeremiah", 52, .old),
        BibleBook("LAM", "Lamentations", 5, .old), BibleBook("EZK", "Ezekiel", 48, .old),
        BibleBook("DAN", "Daniel", 12, .old), BibleBook("HOS", "Hosea", 14, .old),
        BibleBook("JOL", "Joel", 3, .old), BibleBook("AMO", "Amos", 9, .old),
        BibleBook("OBA", "Obadiah", 1, .old), BibleBook("JON", "Jonah", 4, .old),
        BibleBook("MIC", "Micah", 7, .old), BibleBook("NAM", "Nahum", 3, .old),
        BibleBook("HAB", "Habakkuk", 3, .old), BibleBook("ZEP", "Zephaniah", 3, .old),
        BibleBook("HAG", "Haggai", 2, .old), BibleBook("ZEC", "Zechariah", 14, .old),
        BibleBook("MAL", "Malachi", 4, .old),
    ]

    private static let newTestament: [BibleBook] = [
        BibleBook("MAT", "Matthew", 28, .new), BibleBook("MRK", "Mark", 16, .new),
        BibleBook("LUK", "Luke", 24, .new), BibleBook("JHN", "John", 21, .new),
        BibleBook("ACT", "Acts", 28, .new), BibleBook("ROM", "Romans", 16, .new),
        BibleBook("1CO", "1 Corinthians", 16, .new), BibleBook("2CO", "2 Corinthians", 13, .new),
        BibleBook("GAL", "Galatians", 6, .new), BibleBook("EPH", "Ephesians", 6, .new),
        BibleBook("PHP", "Philippians", 4, .new), BibleBook("COL", "Colossians", 4, .new),
        BibleBook("1TH", "1 Thessalonians", 5, .new), BibleBook("2TH", "2 Thessalonians", 3, .new),
        BibleBook("1TI", "1 Timothy", 6, .new), BibleBook("2TI", "2 Timothy", 4, .new),
        BibleBook("TIT", "Titus", 3, .new), BibleBook("PHM", "Philemon", 1, .new),
        BibleBook("HEB", "Hebrews", 13, .new), BibleBook("JAS", "James", 5, .new),
        BibleBook("1PE", "1 Peter", 5, .new), BibleBook("2PE", "2 Peter", 3, .new),
        BibleBook("1JN", "1 John", 5, .new), BibleBook("2JN", "2 John", 1, .new),
        BibleBook("3JN", "3 John", 1, .new), BibleBook("JUD", "Jude", 1, .new),
        BibleBook("REV", "Revelation", 22, .new),
    ]
}
