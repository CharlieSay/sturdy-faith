import FaithModels
import Testing
@testable import PracticeGate

@Suite("Text tools")
struct TextToolsTests {
    @Test("Stems tolerate plurals and common suffixes", arguments: [
        ("believes", "believed"),
        ("believing", "believe"),
        ("perishing", "perish"),
        ("bodies", "body"),
        ("Spirits", "spirit"),
        ("loved", "love"),
    ])
    func stems(_ lhs: String, _ rhs: String) {
        #expect(TextTools.stem(lhs) == TextTools.stem(rhs))
    }

    @Test("Words split on punctuation and fold case and accents")
    func words() {
        #expect(TextTools.words(in: "“Rabbi,” he said—café!") == ["Rabbi", "he", "said", "café"])
        #expect(TextTools.normalised("  Café, au   LAIT! ") == "cafe au lait")
    }

    @Test("Reference forms are recognised", arguments: [
        ("john 3", true), ("JOHN 3!", true), ("jn 3", true), ("jhn 3", true), ("john chapter 3", true),
        ("john ch 3", true), ("john 3:16", true), ("jn3", true), ("john 33", false), ("john 4", false),
        ("3 john", false),
    ])
    func reference(_ text: String, _ expected: Bool) {
        #expect(ReferenceMatcher.names(Fixtures.john3, in: text) == expected)
    }

    @Test("Numbered books and alternative names", arguments: [
        ("1 Corinthians 13 is about love", PassageReference(bookCode: "1CO", bookName: "1 Corinthians", chapter: 13), true),
        ("First Corinthians 13", PassageReference(bookCode: "1CO", bookName: "1 Corinthians", chapter: 13), true),
        ("1 Cor 13", PassageReference(bookCode: "1CO", bookName: "1 Corinthians", chapter: 13), true),
        ("2 Cor 13", PassageReference(bookCode: "1CO", bookName: "1 Corinthians", chapter: 13), false),
        ("Psalm 23", PassageReference(bookCode: "PSA", bookName: "Psalms", chapter: 23), true),
        ("Ps 23", PassageReference(bookCode: "PSA", bookName: "Psalms", chapter: 23), true),
        ("Gen 1", PassageReference(bookCode: "GEN", bookName: "Genesis", chapter: 1), true),
        ("Song of Songs 2", PassageReference(bookCode: "SNG", bookName: "Song of Songs", chapter: 2), true),
    ])
    func numbered(_ text: String, _ reference: PassageReference, _ expected: Bool) {
        #expect(ReferenceMatcher.names(reference, in: text) == expected)
    }
}
