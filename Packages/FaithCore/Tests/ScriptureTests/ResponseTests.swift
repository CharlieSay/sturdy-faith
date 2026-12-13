import FaithModels
import Scripture
import Testing

@Test func shortActionsAndObviousShortcuts() throws {
    let james = try BSB.bundled.chapter(bookCode: "JAS", chapter: 1)
    #expect(Response.problem("Listen before speaking.", in: james) == nil)
    #expect(Response.problem("Call Mum.", in: james) == nil)
    #expect(Response.problem("  CALL mum!", in: james, recent: ["Call Mum."]) != nil)
    for input in ["", "   ", "foobar", "James 1 foobar foobar foobar", "James 1:19", "🙂🙂"] {
        #expect(Response.problem(input, in: james) != nil)
    }
}

@Test func checkEveryChapter() throws {
    for book in Canon.books {
        for number in book.chapters {
            let chapter = try BSB.bundled.chapter(bookCode: book.code, chapter: number)
            let verse = try #require(chapter.verses.first)
            #expect(Response.problem(verse.text, in: chapter) != nil)
            #expect(Response.problem("\(chapter.reference) foobar foobar foobar", in: chapter) != nil)
        }
    }
}
