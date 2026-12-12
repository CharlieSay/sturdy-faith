import FaithModels
import Foundation

/// A chapter in the reading plan.
public struct ReadingPosition: Hashable, Sendable, Codable {
    public let bookCode: String
    public let chapter: Int

    public init(bookCode: String, chapter: Int) {
        self.bookCode = bookCode
        self.chapter = chapter
    }
}

/// The chapter read on a practice day.
public struct ReadingMark: Hashable, Sendable, Codable {
    public let position: ReadingPosition
    /// `PracticeDay.id` of the day it was read.
    public let dayID: String

    public init(position: ReadingPosition, dayID: String) {
        self.position = position
        self.dayID = dayID
    }
}

/// Everything the plan needs to work out a day's chapter.
public struct ReadingPlanState: Hashable, Sendable, Codable {
    /// The chapter to read on the next practice day that has not been read yet.
    public let next: ReadingPosition
    /// The most recent day whose chapter is fixed: read, or kept by `choose(…keeping:)`.
    public let lastRead: ReadingMark?

    public init(next: ReadingPosition, lastRead: ReadingMark?) {
        self.next = next
        self.lastRead = lastRead
    }
}

/// One chapter per practice day through Charlie's current book.
///
/// - Within a practice day the chapter never changes. Once read, that day keeps showing what was read.
/// - A missed day does not skip a chapter: the next practice day shows the chapter after the last one read.
/// - After a book's last chapter the plan moves to chapter 1 of the next book in canonical order
///   (Revelation wraps round to Genesis).
/// - Changing book keeps today's read chapter, so the change shows from the next unread day.
///   A caller can also keep today's chapter before it is read (its questions or response have passed).
public enum ReadingPlan {
    /// The plan before Charlie picks a book.
    public static let initial = ReadingPlanState(next: ReadingPosition(bookCode: "GEN", chapter: 1), lastRead: nil)

    /// The chapter for `day`.
    public static func position(on day: PracticeDay, state: ReadingPlanState) -> ReadingPosition {
        if let lastRead = state.lastRead, lastRead.dayID == day.id { return lastRead.position }
        return state.next
    }

    /// Records that `day`'s chapter has been read. Reading twice on one day changes nothing.
    public static func markRead(on day: PracticeDay, state: ReadingPlanState) -> ReadingPlanState {
        if state.lastRead?.dayID == day.id { return state }
        let read = state.next
        return ReadingPlanState(next: position(after: read), lastRead: ReadingMark(position: read, dayID: day.id))
    }

    /// Starts `bookCode` at `chapter` (default 1) from the next unread practice day.
    /// With `keeping`, that day's chapter stays as it is and the new book starts the day after,
    /// as if it had been read. Reading it later that day then leaves the chosen book in place.
    public static func choose(
        bookCode: String,
        chapter: Int = 1,
        state: ReadingPlanState,
        keeping day: PracticeDay? = nil
    ) throws(ScriptureError) -> ReadingPlanState {
        guard let book = Canon.book(code: bookCode) else { throw .unknownBook(bookCode) }
        guard book.chapters.contains(chapter) else {
            throw .chapterOutOfRange(bookCode: bookCode, chapter: chapter)
        }
        let kept = day.map { ReadingMark(position: position(on: $0, state: state), dayID: $0.id) } ?? state.lastRead
        return ReadingPlanState(next: ReadingPosition(bookCode: bookCode, chapter: chapter), lastRead: kept)
    }

    /// The chapter after `position`, rolling into the next book after the last chapter.
    /// An unknown book code restarts at Genesis 1 rather than trapping.
    public static func position(after position: ReadingPosition) -> ReadingPosition {
        guard let book = Canon.book(code: position.bookCode) else { return initial.next }
        if position.chapter < book.chapterCount {
            return ReadingPosition(bookCode: book.code, chapter: max(1, position.chapter + 1))
        }
        let nextBook = Canon.book(after: book.code) ?? book
        return ReadingPosition(bookCode: nextBook.code, chapter: 1)
    }

    /// The reference other features show and store, e.g. "John 3".
    public static func reference(for position: ReadingPosition) throws(ScriptureError) -> PassageReference {
        guard let book = Canon.book(code: position.bookCode) else { throw .unknownBook(position.bookCode) }
        guard book.chapters.contains(position.chapter) else {
            throw .chapterOutOfRange(bookCode: position.bookCode, chapter: position.chapter)
        }
        return book.reference(chapter: position.chapter)
    }
}
