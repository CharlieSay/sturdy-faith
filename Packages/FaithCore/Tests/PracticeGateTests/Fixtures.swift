import FaithModels
import Foundation
@testable import PracticeGate

/// Plain-value fixtures shared by the Practice Gate tests.
enum Fixtures {
    static let john3 = PassageReference(bookCode: "JHN", bookName: "John", chapter: 3)

    /// A few verses of John 3 in the BSB (public domain).
    static let bsb = Passage(
        reference: john3,
        translation: .bsb,
        verses: [
            Verse(number: 1, text: "Now there was a man of the Pharisees named Nicodemus, a leader of the Jews."),
            Verse(number: 2, text: "He came to Jesus at night and said, “Rabbi, we know that You are a teacher who has come from God. For no one could perform the signs You are doing if God were not with him.”"),
            Verse(number: 3, text: "Jesus replied, “Truly, truly, I tell you, no one can see the kingdom of God unless he is born again.”"),
            Verse(number: 4, text: "“How can a man be born when he is old?” Nicodemus asked. “Can he enter his mother’s womb a second time to be born?”"),
            Verse(number: 5, text: "Jesus answered, “Truly, truly, I tell you, no one can enter the kingdom of God unless he is born of water and the Spirit."),
            Verse(number: 16, text: "For God so loved the world that He gave His one and only Son, that everyone who believes in Him shall not perish but have eternal life."),
        ]
    )

    /// A stand-in for the NIV wording of verse 1 (not the real NIV text).
    /// It uses words the BSB fixture does not: "ruling", "council", "member".
    static let niv = Passage(
        reference: john3,
        translation: .nivUK,
        verses: [
            Verse(number: 1, text: "There was a Pharisee called Nicodemus, a member of the ruling council."),
        ]
    )

    static let today = PracticeDay(year: 2026, month: 12, day: 10)

    static func daysAgo(_ count: Int) -> PracticeDay {
        today.adding(days: -count, in: TimeZone(identifier: "Europe/London")!)
    }

    static func context(
        niv: Passage? = nil,
        recent: [PastResponse] = []
    ) -> ResponseContext {
        ResponseContext(today: today, bsb: bsb, niv: niv, recent: recent)
    }

    /// A passage long enough to need trimming before it goes to the model.
    static func longPassage(verses: Int, wordsPerVerse: Int) -> Passage {
        let words = (0..<wordsPerVerse).map { "word\($0)" }.joined(separator: " ")
        return Passage(
            reference: PassageReference(bookCode: "PSA", bookName: "Psalms", chapter: 119),
            translation: .bsb,
            verses: (1...verses).map { Verse(number: $0, text: words) }
        )
    }
}
