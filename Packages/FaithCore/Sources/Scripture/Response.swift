import FaithModels
import Foundation

/// Catch empty, copied or repeated text. The reader decides what the verse means.
public enum Response {
    public static func problem(_ line: String, in chapter: Passage, recent: [String] = []) -> String? {
        func words(_ text: String) -> [Substring] {
            text.lowercased().split { !$0.isLetter }
        }
        let answer = words(line)
        let title = words(chapter.reference.description)
        let body = line.lowercased().hasPrefix(chapter.reference.description.lowercased()) ? Array(answer.dropFirst(title.count)) : answer
        guard Set(body).count >= 2 else { return "Write a short response in your own words." }
        if chapter.verses.contains(where: { words($0.text) == answer || words($0.text) == body }) {
            return "What will you do in response to this verse?"
        }
        if recent.contains(where: { words($0) == answer }) {
            return "You wrote this recently. What could you do today?"
        }
        return nil
    }
}
