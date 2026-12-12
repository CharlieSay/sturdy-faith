import FaithModels
import Foundation

/// Turns the `content` of a YouVersion passage response (`format=html`) into numbered verses.
///
/// Verse starts are marked `<span class="yv-v" v="N"></span>`, followed by a label
/// `<span class="yv-vlbl">N</span>`. That markup is not described in the REST reference; it is taken
/// from the official Swift SDK's parser tests (github.com/youversion/platform-sdk-swift,
/// Tests/YouVersionPlatformCoreTests/BibleTextNodeTests.swift). Request with
/// `include_headings=false&include_notes=false` so only verse text remains.
///
/// Display and plain word-matching only. The output must never be given to any model.
public enum YouVersionChapter {
    /// The largest response accepted, in bytes. The longest chapter (Psalm 119) is well under 100 KB,
    /// so anything near this is not a chapter and is refused before any pattern runs over it.
    public static let maxResponseBytes = 1_000_000

    /// Verses in order. Empty when the markup has no verse markers or is over `maxResponseBytes`,
    /// which callers treat as a failure.
    public static func verses(fromHTML html: String) -> [Verse] {
        guard html.utf8.count <= maxResponseBytes else { return [] }
        let unlabelled = html.replacing(labelPattern, with: "")
        let markers = unlabelled.matches(of: markerPattern)
        var verses: [Verse] = []
        for (index, marker) in markers.enumerated() {
            guard let number = verseNumber(in: unlabelled[marker.range]) else { continue }
            let end = index + 1 < markers.count ? markers[index + 1].range.lowerBound : unlabelled.endIndex
            let text = plainText(unlabelled[marker.range.upperBound..<end])
            guard !text.isEmpty else { continue }
            if let last = verses.last, last.number == number {
                verses[verses.count - 1] = Verse(number: number, text: last.text + " " + text)
            } else {
                verses.append(Verse(number: number, text: text))
            }
        }
        return verses
    }

    /// Strips tags (block tags become a space, inline tags vanish), decodes entities, collapses whitespace.
    static func plainText(_ fragment: Substring) -> String {
        let withoutTags = String(fragment)
            .replacing(blockTagPattern, with: " ")
            .replacing(tagPattern, with: "")
        return decodeEntities(withoutTags)
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    static func decodeEntities(_ text: String) -> String {
        text.replacing(entityPattern) { match in
            let name = String(match.output.1)
            if let named = namedEntities[name] { return named }
            if name.hasPrefix("#x") || name.hasPrefix("#X"), let code = UInt32(name.dropFirst(2), radix: 16),
               let scalar = Unicode.Scalar(code) { return String(Character(scalar)) }
            if name.hasPrefix("#"), let code = UInt32(name.dropFirst()), let scalar = Unicode.Scalar(code) {
                return String(Character(scalar))
            }
            return String(match.output.0)
        }
    }

    private static func verseNumber(in marker: Substring) -> Int? {
        marker.firstMatch(of: verseAttributePattern).flatMap { Int($0.output.1) }
    }

    // Computed: Regex is not Sendable, so it cannot be a stored static.
    // Every repeat is bounded and no class can run past a "<", so a malformed body can't make a
    // match attempt scan the rest of the document.
    private static var labelPattern: Regex<Substring> {
        #/<span\b[^<>]{0,512}\bclass="(?:[^"<>]{0,256}\s)?yv-vlbl(?:\s[^"<>]{0,256})?"[^<>]{0,512}>[^<]{0,64}</span>/#
    }
    private static var markerPattern: Regex<Substring> {
        #/<span\b[^<>]{0,512}\bclass="(?:[^"<>]{0,256}\s)?yv-v(?:\s[^"<>]{0,256})?"[^<>]{0,512}>/#
    }
    private static var verseAttributePattern: Regex<(Substring, Substring)> { #/\sv="(\d{1,4})/# }
    private static var blockTagPattern: Regex<Substring> { #/(?i)<\/?(?:div|p|br|li|tr|td|table|h[1-6])\b[^<>]{0,1024}>/# }
    private static var tagPattern: Regex<Substring> { #/<[^<>]{0,1024}>/# }
    private static var entityPattern: Regex<(Substring, Substring)> { #/&(#[0-9]{1,8}|#[xX][0-9a-fA-F]{1,8}|[a-zA-Z]{1,32});/# }

    private static let namedEntities: [String: String] = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ",
        "lsquo": "\u{2018}", "rsquo": "\u{2019}", "ldquo": "\u{201C}", "rdquo": "\u{201D}",
        "mdash": "\u{2014}", "ndash": "\u{2013}", "hellip": "\u{2026}",
    ]
}
