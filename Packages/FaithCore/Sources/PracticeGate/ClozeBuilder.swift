import FaithModels

/// Deterministic fill-in-the-blank questions from a BSB passage. No AI.
///
/// Picks verses and words with a generator seeded by the practice day and reference, so the
/// questions are stable for a day and change from day to day. Blanks a distinctive word
/// (4+ letters, not a stopword, once in its verse) and offers three other distinctive words
/// from the passage as distractors, preferring ones not in the same verse.
public enum ClozeBuilder {
    public static let blank = "_____"
    static let minimumWordLength = 4

    public static func questions(from passage: Passage, day: PracticeDay, count: Int = 2) -> [Question] {
        let spots = passage.verses.indices.map { WordSpot.all(in: passage.verses[$0].text, verseIndex: $0) }
        let vocabulary = Vocabulary(spots: spots.flatMap { $0 })
        let eligible = spots.indices.filter { !answerCandidates(in: spots[$0]).isEmpty }
        guard count > 0, !eligible.isEmpty, vocabulary.entries.count >= 4 else { return [] }

        var generator = SeededGenerator(day: day, reference: passage.reference, purpose: "cloze")
        let order = generator.shuffled(eligible)
        var usedStems: Set<String> = []
        var questions: [Question] = []
        // First pass: one question per verse. Second pass: reuse verses if there are too few.
        for attempt in 0..<(order.count * 2) where questions.count < count {
            let verseIndex = order[attempt % order.count]
            let candidates = answerCandidates(in: spots[verseIndex]).filter { !usedStems.contains($0.stem) }
            guard !candidates.isEmpty else { continue }
            let answer = candidates[generator.next(below: candidates.count)]
            guard let question = makeQuestion(
                answer: answer,
                verse: passage.verses[verseIndex],
                vocabulary: vocabulary,
                verseStems: Set(spots[verseIndex].map(\.stem)),
                id: "\(day.id)-cloze-\(questions.count + 1)",
                generator: &generator
            ) else { continue }
            usedStems.insert(answer.stem)
            questions.append(question)
        }
        return questions
    }

    private static func answerCandidates(in verseSpots: [WordSpot]) -> [WordSpot] {
        let counts = Dictionary(verseSpots.map { ($0.key, 1) }, uniquingKeysWith: +)
        let candidates = verseSpots.filter { isQuizWord($0.key) && counts[$0.key] == 1 }
        let longer = candidates.filter { $0.key.count >= 5 }
        return longer.isEmpty ? candidates : longer
    }

    /// A rough word-form class from the ending. Deterministic, no tagging.
    static func wordShape(_ key: String) -> String {
        ["ing", "ed", "ly", "ness", "s"].first { key.hasSuffix($0) } ?? "other"
    }

    static func isQuizWord(_ key: String) -> Bool {
        key.count >= minimumWordLength && TextTools.isDistinctive(key)
    }

    private static func makeQuestion(
        answer: WordSpot,
        verse: Verse,
        vocabulary: Vocabulary,
        verseStems: Set<String>,
        id: String,
        generator: inout SeededGenerator
    ) -> Question? {
        let others = vocabulary.entries.filter { $0.stem != answer.stem }
        let outsideVerse = others.filter { !verseStems.contains($0.stem) }
        let pool = outsideVerse.count >= 3 ? outsideVerse : others
        guard pool.count >= 3 else { return nil }
        let isProperNoun = vocabulary.display(for: answer.stem)?.first?.isUppercase == true
        let answerText = isProperNoun ? answer.surface : answer.surface.lowercased()
        let shuffled = generator.shuffled(pool)
        // Words of the same shape ("loved"/"believed", "signs"/"waters") make plausible distractors.
        let shape = wordShape(answer.key)
        let ranked = shuffled.filter { wordShape($0.stemSource) == shape } + shuffled.filter { wordShape($0.stemSource) != shape }
        let distractors = Array(ranked.map(\.display)
            .filter { $0.lowercased() != answerText.lowercased() }
            .prefix(3))
        guard distractors.count == 3 else { return nil }
        let choices = generator.shuffled([answerText] + distractors)
        guard let correctIndex = choices.firstIndex(of: answerText) else { return nil }
        var prompt = verse.text
        prompt.replaceSubrange(answer.range, with: blank)
        return Question(
            id: id,
            prompt: prompt,
            choices: choices,
            correctIndex: correctIndex,
            source: .cloze,
            verseNumber: verse.number
        )
    }
}

/// One word in a verse, with where it sits.
struct WordSpot {
    let verseIndex: Int
    let range: Range<String.Index>
    let surface: String
    let key: String
    let stem: String
    let startsSentence: Bool

    static func all(in text: String, verseIndex: Int) -> [WordSpot] {
        var spots: [WordSpot] = []
        var index = text.startIndex
        var sentenceStart = true
        while index < text.endIndex {
            let character = text[index]
            guard character.isLetter || character.isNumber else {
                if ".!?".contains(character) { sentenceStart = true }
                index = text.index(after: index)
                continue
            }
            var end = index
            while end < text.endIndex, text[end].isLetter || text[end].isNumber { end = text.index(after: end) }
            let surface = String(text[index..<end])
            spots.append(WordSpot(
                verseIndex: verseIndex,
                range: index..<end,
                surface: surface,
                key: TextTools.fold(surface),
                stem: TextTools.stem(surface),
                startsSentence: sentenceStart
            ))
            sentenceStart = false
            index = end
        }
        return spots
    }
}

/// The passage's distinctive words, one entry per stem, in order of first appearance.
struct Vocabulary {
    struct Entry {
        let stem: String
        let display: String
        /// The folded word this entry was first seen as.
        let stemSource: String
    }

    let entries: [Entry]

    init(spots: [WordSpot]) {
        let quizSpots = spots.filter { ClozeBuilder.isQuizWord($0.key) && $0.key.allSatisfy(\.isLetter) }
        let byStem = Dictionary(grouping: quizSpots, by: \.stem)
        var seen: Set<String> = []
        entries = quizSpots.compactMap { spot in
            guard seen.insert(spot.stem).inserted, let all = byStem[spot.stem] else { return nil }
            return Entry(stem: spot.stem, display: Self.display(of: spot, among: all), stemSource: spot.key)
        }
    }

    func display(for stem: String) -> String? {
        entries.first { $0.stem == stem }?.display
    }

    /// Proper nouns keep their capital; everything else is lowercase so case gives nothing away.
    private static func display(of first: WordSpot, among all: [WordSpot]) -> String {
        let alwaysCapitalised = all.allSatisfy { $0.surface.first?.isUppercase == true }
        let capitalisedMidSentence = all.contains { !$0.startsSentence }
        return alwaysCapitalised && capitalisedMidSentence ? first.surface : first.surface.lowercased()
    }
}
