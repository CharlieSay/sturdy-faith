import FaithModels
import Foundation

/// Why a passage or plan operation could not be done. Never carries Scripture text.
public enum ScriptureError: Error, Hashable, Sendable {
    case unknownBook(String)
    case chapterOutOfRange(bookCode: String, chapter: Int)
    case resourceMissing(bookCode: String)
    case malformedResource(bookCode: String)
}

extension BibleBook {
    /// The reference for one chapter of this book, as other features expect it.
    public func reference(chapter: Int) -> PassageReference {
        PassageReference(bookCode: code, bookName: referenceName, chapter: chapter)
    }
}
