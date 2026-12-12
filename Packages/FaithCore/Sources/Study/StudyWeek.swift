import FaithModels
import Foundation

/// A Monday-to-Sunday week of practice days (04:00 to 04:00), for weekly counts.
/// Counts only. There is no streak concept (D18).
public struct StudyWeek: Hashable, Sendable {
    public let monday: PracticeDay
    public let days: [PracticeDay]

    private init(monday: PracticeDay, timeZone: TimeZone) {
        self.monday = monday
        self.days = (0..<7).map { monday.adding(days: $0, in: timeZone) }
    }

    /// The week whose practice days include the one containing `instant`.
    public static func containing(_ instant: Date, in timeZone: TimeZone) -> StudyWeek {
        let day = PracticeDay.containing(instant, in: timeZone)
        // Gregorian weekday: 1 = Sunday, 2 = Monday ... 7 = Saturday.
        let daysSinceMonday = (day.weekday(in: timeZone) + 5) % 7
        return StudyWeek(monday: day.adding(days: -daysSinceMonday, in: timeZone), timeZone: timeZone)
    }

    /// How many of `instants` fall on a practice day in this week.
    public func count(of instants: [Date], in timeZone: TimeZone) -> Int {
        let members = Set(days)
        return instants.filter { members.contains(PracticeDay.containing($0, in: timeZone)) }.count
    }
}
