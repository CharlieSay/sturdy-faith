import Foundation

/// Formats a stored practice-day id ("yyyy-MM-dd") as a mono label, e.g. "THU 10 DEC".
/// Uses the practice day's own date, not the wall clock: before 04:00 they differ.
enum DayLabel {
    /// Adds the year when it isn't `currentYear`, e.g. "MON 29 DEC 2025".
    static func text(for id: String, currentYear: Int? = nil) -> String {
        let parse = Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()
        guard let date = try? Date(id, strategy: parse) else { return id }
        var style = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        style.timeZone = .gmt
        if let currentYear, !id.hasPrefix("\(currentYear)-") {
            style = style.year()
        }
        return date.formatted(style).uppercased()
    }
}
