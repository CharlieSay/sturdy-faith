import Foundation

/// Plain, deterministic text handling. No ML: safe to run on NIV text (spec, D12).
enum TextTools {
    /// Runs of letters or digits, as written. Punctuation and spaces split words.
    static func words(in text: String) -> [String] {
        var result: [String] = []
        var current = ""
        for character in text {
            if character.isLetter || character.isNumber {
                current.append(character)
            } else if !current.isEmpty {
                result.append(current)
                current = ""
            }
        }
        if !current.isEmpty { result.append(current) }
        return result
    }

    /// Lowercased, accent-folded words. Used for every comparison.
    static func keys(in text: String) -> [String] {
        words(in: text).map(fold)
    }

    static func fold(_ word: String) -> String {
        word.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_GB"))
            .lowercased()
    }

    /// Case-, accent- and punctuation-insensitive form of a whole line.
    static func normalised(_ text: String) -> String {
        keys(in: text).joined(separator: " ")
    }

    static func isStopword(_ key: String) -> Bool {
        Stopwords.english.contains(key) || Stopwords.generic.contains(key)
    }

    /// A content word specific enough to show engagement with a passage.
    static func isDistinctive(_ key: String) -> Bool {
        key.count >= 3 && key.allSatisfy(\.isLetter) && !isStopword(key)
    }

    /// A light suffix stripper so "believes", "believed" and "believing" match.
    /// Both sides of every comparison go through it, so it only has to be consistent.
    static func stem(_ word: String) -> String {
        var stem = fold(word)
        if stem.hasSuffix("ies"), stem.count > 4 {
            stem = String(stem.dropLast(3)) + "y"
        } else if stem.hasSuffix("sses") || stem.hasSuffix("shes") || stem.hasSuffix("ches") || stem.hasSuffix("xes") {
            stem = String(stem.dropLast(2))
        } else if stem.hasSuffix("s"), !stem.hasSuffix("ss"), !stem.hasSuffix("us"), stem.count > 3 {
            stem = String(stem.dropLast())
        }
        if stem.hasSuffix("ing"), stem.count > 5 {
            stem = String(stem.dropLast(3))
        } else if stem.hasSuffix("ed"), stem.count > 4 {
            stem = String(stem.dropLast(2))
        }
        if stem.hasSuffix("e"), stem.count > 3 {
            stem = String(stem.dropLast())
        }
        return stem
    }

    /// 1 minus the normalised Levenshtein distance, on normalised text. 1 means identical.
    static func editSimilarity(_ lhs: String, _ rhs: String, limit: Int = 600) -> Double {
        let a = Array(normalised(lhs).prefix(limit))
        let b = Array(normalised(rhs).prefix(limit))
        let longest = max(a.count, b.count)
        guard longest > 0 else { return 1 }
        return 1 - Double(levenshtein(a, b)) / Double(longest)
    }

    private static func levenshtein(_ a: [Character], _ b: [Character]) -> Int {
        guard !a.isEmpty else { return b.count }
        guard !b.isEmpty else { return a.count }
        var previous = Array(0...b.count)
        for (i, ca) in a.enumerated() {
            var current = [i + 1] + Array(repeating: 0, count: b.count)
            for (j, cb) in b.enumerated() {
                current[j + 1] = min(previous[j + 1] + 1, current[j] + 1, previous[j] + (ca == cb ? 0 : 1))
            }
            previous = current
        }
        return previous[b.count]
    }
}
