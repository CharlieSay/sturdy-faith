import FaithModels
import Testing
@testable import PracticeGate

@Suite("Response check")
struct ResponseCheckTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let text: String
        var niv: Passage? = nil
        var recent: [PastResponse] = []
        let expected: ResponseProblem?
        var testDescription: String { name }
    }

    static let yesterdayText = "Born again by water and the Spirit, not by my own effort"

    static let cases: [Case] = [
        Case(name: "foobar", text: "foobar", expected: .tooShort),
        Case(name: "foobar padded to length", text: "foobar foobar foobar foobar foobar", expected: .notAboutPassage),
        Case(name: "empty", text: "", expected: .empty),
        Case(name: "whitespace only", text: "   \n ", expected: .empty),
        Case(name: "too few words", text: "Nicodemus came secretly", expected: .tooShort),
        Case(name: "too few characters", text: "be born of it", expected: .tooShort),
        Case(name: "unrelated sentence", text: "Busy day at work with meetings ahead", expected: .notAboutPassage),
        Case(name: "generic words only", text: "God is good and Jesus is Lord", expected: .notAboutPassage),
        Case(name: "distinctive BSB word", text: "I need the Spirit to make me new", expected: nil),
        Case(name: "plural and suffix tolerance", text: "Grateful that whoever believed is not perishing", expected: nil),
        Case(name: "case and punctuation", text: "NICODEMUS!!! asked honest questions; so can I.", expected: nil),
        Case(name: "names only the reference", text: "Reading John 3 again before work", expected: nil),
        Case(name: "names only the reference, abbreviated", text: "Reading Jn 3 again before work", expected: nil),
        Case(name: "names only the reference, with chapter", text: "Reading John chapter 3 before work", expected: nil),
        Case(name: "names only the reference, with verse", text: "Reading John 3:16 before work", expected: nil),
        Case(name: "wrong chapter is not the reference", text: "Reading John 4 again before work", expected: .notAboutPassage),
        Case(name: "NIV-only word with NIV cached", text: "I don't need a seat on any ruling council", niv: Fixtures.niv, expected: nil),
        Case(name: "NIV-only word without NIV", text: "I don't need a seat on any ruling council", expected: .notAboutPassage),
        Case(
            name: "exact repeat of yesterday",
            text: yesterdayText,
            recent: [PastResponse(day: Fixtures.daysAgo(1), text: yesterdayText)],
            expected: .tooSimilar(to: Fixtures.daysAgo(1))
        ),
        Case(
            name: "lightly edited repeat from 10 days ago",
            text: "Born again of water and the Spirit, not by my effort!",
            recent: [PastResponse(day: Fixtures.daysAgo(10), text: yesterdayText)],
            expected: .tooSimilar(to: Fixtures.daysAgo(10))
        ),
        Case(
            name: "repeat from 14 days ago is still too recent",
            text: yesterdayText,
            recent: [PastResponse(day: Fixtures.daysAgo(14), text: yesterdayText)],
            expected: .tooSimilar(to: Fixtures.daysAgo(14))
        ),
        Case(
            name: "repeat from 15 days ago is allowed",
            text: yesterdayText,
            recent: [PastResponse(day: Fixtures.daysAgo(15), text: yesterdayText)],
            expected: nil
        ),
        Case(
            name: "different response passes beside recent ones",
            text: "Like Nicodemus I can come with my questions at night",
            recent: [
                PastResponse(day: Fixtures.daysAgo(1), text: yesterdayText),
                PastResponse(day: Fixtures.daysAgo(3), text: "God so loved the world, and that includes me"),
            ],
            expected: nil
        ),
    ]

    @Test("Seam 2 response cases", arguments: cases)
    func responseCases(_ testCase: Case) {
        let context = Fixtures.context(niv: testCase.niv, recent: testCase.recent)
        #expect(ResponseCheck.problem(testCase.text, context: context) == testCase.expected)
    }

    @Test("Injected semantic similarity flags a paraphrase")
    func semanticNearDuplicate() {
        let past = PastResponse(day: Fixtures.daysAgo(5), text: "The Spirit gives new birth, not my effort")
        let context = Fixtures.context(recent: [past])
        let text = "New birth comes from the Spirit and not from trying"
        let always: SemanticSimilarity = { _, _ in 0.97 }
        let never: SemanticSimilarity = { _, _ in 0.2 }
        let unavailable: SemanticSimilarity = { _, _ in nil }

        #expect(ResponseCheck.problem(text, context: context, semanticSimilarity: always) == .tooSimilar(to: past.day))
        #expect(ResponseCheck.problem(text, context: context, semanticSimilarity: never) == nil)
        #expect(ResponseCheck.problem(text, context: context, semanticSimilarity: unavailable) == nil)
        #expect(ResponseCheck.problem(text, context: context) == nil)
    }

    @Test("Semantic similarity ignores responses older than the window")
    func semanticOutsideWindow() {
        let past = PastResponse(day: Fixtures.daysAgo(15), text: "The Spirit gives new birth, not my effort")
        let always: SemanticSimilarity = { _, _ in 0.99 }
        let problem = ResponseCheck.problem(
            "New birth comes from the Spirit and not from trying",
            context: Fixtures.context(recent: [past]),
            semanticSimilarity: always
        )
        #expect(problem == nil)
    }

    @Test("Each failure reason is calm and names the passage where it helps")
    func reasons() {
        let reference = Fixtures.john3
        #expect(ResponseProblem.empty.message(for: reference) == "Write one line about John 3.")
        #expect(ResponseProblem.tooShort.message(for: reference).contains("at least 4 words"))
        #expect(ResponseProblem.notAboutPassage.message(for: reference) == "Mention something from John 3.")
        #expect(ResponseProblem.tooSimilar(to: Fixtures.daysAgo(2)).message(for: reference).contains("John 3"))
    }

    @Test("Verdict wraps the problem")
    func verdict() {
        let pass = ResponseCheck.verdict("I need the Spirit to make me new", context: Fixtures.context())
        let fail = ResponseCheck.verdict("foobar foobar foobar foobar", context: Fixtures.context())
        #expect(pass == .passed)
        #expect(fail == .failed("Mention something from John 3."))
    }
}

@Suite("Edit similarity")
struct EditSimilarityTests {
    @Test(arguments: [
        ("same words", "Same words!", 1.0),
        ("", "", 1.0),
        ("abc", "", 0.0),
    ])
    func similarity(_ lhs: String, _ rhs: String, _ expected: Double) {
        #expect(abs(TextTools.editSimilarity(lhs, rhs) - expected) < 0.0001)
    }

    @Test("Lightly edited text stays above the threshold")
    func lightlyEdited() {
        let score = TextTools.editSimilarity(
            ResponseCheckTests.yesterdayText,
            "Born again of water and the Spirit, not by my effort!"
        )
        #expect(score >= ResponseRules.standard.editSimilarityThreshold)
    }
}
