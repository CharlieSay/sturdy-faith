import Foundation

public enum Translation: String, Hashable, Sendable, Codable {
    /// Berean Standard Bible. Public domain (CC0). Bundled; the only text any model may see.
    case bsb
    /// NIV UK via YouVersion. Display only. Never given to any model.
    case nivUK
}

public struct PassageReference: Hashable, Sendable, Codable, CustomStringConvertible {
    /// Stable book code, e.g. "GEN", "JHN" (USFM style).
    public let bookCode: String
    /// Display name, e.g. "John".
    public let bookName: String
    public let chapter: Int

    public init(bookCode: String, bookName: String, chapter: Int) {
        self.bookCode = bookCode
        self.bookName = bookName
        self.chapter = chapter
    }

    public var description: String { "\(bookName) \(chapter)" }
}

public struct Verse: Hashable, Sendable, Codable {
    public let number: Int
    public let text: String

    public init(number: Int, text: String) {
        self.number = number
        self.text = text
    }
}

public struct Passage: Hashable, Sendable, Codable {
    public let reference: PassageReference
    public let translation: Translation
    public let verses: [Verse]

    public init(reference: PassageReference, translation: Translation, verses: [Verse]) {
        self.reference = reference
        self.translation = translation
        self.verses = verses
    }

    public var plainText: String { verses.map(\.text).joined(separator: " ") }
}
