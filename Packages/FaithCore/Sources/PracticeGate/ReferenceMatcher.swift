import FaithModels

/// Recognises a response that names today's reference: "John 3", "Jn 3", "John chapter 3",
/// "John 3:16", "1 Cor 13", "First Corinthians 13", "Psalm 23".
enum ReferenceMatcher {
    private static let chapterWords: Set<String> = ["chapter", "chapters", "ch", "chap"]

    static func names(_ reference: PassageReference, in text: String) -> Bool {
        let tokens = referenceTokens(text)
        let book = bookForm(reference)
        let chapter = String(reference.chapter)
        guard tokens.count > 1 else { return false }
        for start in tokens.indices {
            guard let afterBook = matchBook(book, in: tokens, at: start) else { continue }
            var index = afterBook
            if index < tokens.count, chapterWords.contains(tokens[index]) { index += 1 }
            if index < tokens.count, tokens[index] == chapter { return true }
        }
        return false
    }

    /// Lowercased tokens with letters and digits split apart ("jn3" → "jn", "3")
    /// and ordinals turned into digits ("first" → "1").
    static func referenceTokens(_ text: String) -> [String] {
        TextTools.keys(in: text).map { BookAbbreviations.ordinals[$0] ?? $0 }.flatMap(splitLettersAndDigits)
    }

    private struct BookForm {
        /// The book's number, e.g. "1" for 1 Corinthians. Nil for unnumbered books.
        let number: String?
        /// Accepted name forms, each a token sequence.
        let names: [[String]]
    }

    private static func bookForm(_ reference: PassageReference) -> BookForm {
        var nameTokens = referenceTokens(reference.bookName)
        var number: String?
        if let first = nameTokens.first, first.allSatisfy(\.isNumber) {
            number = first
            nameTokens.removeFirst()
        }
        let codeTokens = referenceTokens(reference.bookCode).filter { !$0.allSatisfy(\.isNumber) }
        let abbreviations = (BookAbbreviations.byCode[reference.bookCode.uppercased()] ?? []).map { [$0] }
        return BookForm(number: number, names: [nameTokens, codeTokens] + abbreviations)
    }

    /// The token index just after a matched book name, or nil.
    private static func matchBook(_ book: BookForm, in tokens: [String], at start: Int) -> Int? {
        var index = start
        if let number = book.number {
            guard index < tokens.count, tokens[index] == number else { return nil }
            index += 1
        }
        for name in book.names where !name.isEmpty {
            if let end = match(name, in: tokens, at: index) { return end }
        }
        return nil
    }

    private static func match(_ name: [String], in tokens: [String], at start: Int) -> Int? {
        guard start + name.count <= tokens.count else { return nil }
        if name.count == 1 {
            return wordMatches(tokens[start], name[0]) ? start + 1 : nil
        }
        let slice = tokens[start..<(start + name.count)]
        return zip(slice, name).allSatisfy { TextTools.stem($0) == TextTools.stem($1) } ? start + name.count : nil
    }

    /// Exact, same stem ("psalm"/"psalms") or a 3+ letter prefix of the name ("gen", "matt").
    private static func wordMatches(_ token: String, _ name: String) -> Bool {
        guard token.allSatisfy(\.isLetter) else { return false }
        if token == name || TextTools.stem(token) == TextTools.stem(name) { return true }
        return token.count >= 3 && name.hasPrefix(token)
    }

    private static func splitLettersAndDigits(_ token: String) -> [String] {
        var parts: [String] = []
        var current = ""
        for character in token {
            if let last = current.last, last.isNumber != character.isNumber {
                parts.append(current)
                current = ""
            }
            current.append(character)
        }
        if !current.isEmpty { parts.append(current) }
        return parts
    }
}
