import Foundation
import SwiftData

/// SwiftData models owned by the Prayer feature.
enum PrayerModels {
    static var all: [any PersistentModel.Type] { [PrayerItem.self] }
}

/// One thing Charlie is praying for.
/// Private content: never log, notify or send the text anywhere.
@Model
final class PrayerItem {
    static let maxLength = 200

    var text: String
    var createdAt: Date
    /// Set when Charlie marks the prayer answered. Nil while it is still open.
    var answeredAt: Date?

    init(text: String, createdAt: Date) {
        self.text = text
        self.createdAt = createdAt
    }

    /// Trims the typed text and caps its length. Nil when nothing is left to save.
    static func cleaned(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : String(trimmed.prefix(maxLength))
    }
}
