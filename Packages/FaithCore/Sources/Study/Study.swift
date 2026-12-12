import Foundation

/// A TheosU course tracked by hand. The app only opens links to it: no login, no scraping,
/// and no TheosU content is stored or given to any model (research/theosu.md).
public struct StudyCourse: Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let lessons: ClosedRange<Int>
    /// The course page. Uscreen universal link: opens the TheosU app when installed, else Safari.
    public let url: URL

    public init(id: String, title: String, lessons: ClosedRange<Int>, url: URL) {
        self.id = id
        self.title = title
        self.lessons = lessons
        self.url = url
    }

    /// First track (D6). 62 lessons, per the public course page.
    public static let booksOfTheBible = StudyCourse(
        id: "books-of-the-bible",
        title: "Books of the Bible",
        lessons: 1...62,
        url: staticURL("https://my.theosu.ca/programs/books-of-the-bible")
    )

    public var lessonCount: Int { lessons.count }

    /// Per-lesson URLs are unknown (they need a login to see), so every lesson opens the course page.
    public func url(forLesson lesson: Int) -> URL? {
        lessons.contains(lesson) ? url : nil
    }

    /// The lowest lesson not ticked yet, or nil when every lesson is ticked.
    public func nextLesson(ticked: Set<Int>) -> Int? {
        lessons.first { !ticked.contains($0) }
    }

    /// How many of this course's lessons are ticked. Self-reported.
    public func tickedCount(_ ticked: Set<Int>) -> Int {
        ticked.filter(lessons.contains).count
    }
}

private func staticURL(_ string: StaticString) -> URL {
    guard let url = URL(string: "\(string)") else {
        preconditionFailure("Invalid built-in URL")
    }
    return url
}
