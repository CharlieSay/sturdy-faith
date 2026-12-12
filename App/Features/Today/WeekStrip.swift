import FaithModels
import SwiftData
import SwiftUI

/// One practice day in the week strip.
struct WeekMark: Identifiable, Equatable {
    let id: String
    let letter: String
    let done: Bool
    let isToday: Bool

    /// The seven practice days ending on `day`, oldest first, marked done where the practice was completed.
    @MainActor
    static func week(endingOn day: PracticeDay, context: ModelContext) -> [WeekMark] {
        let zone = PracticeClock.timeZone
        let days = (0..<7).reversed().map { day.adding(days: -$0, in: zone) }
        let ids = days.map(\.id)
        let descriptor = FetchDescriptor<PracticeRecord>(
            predicate: #Predicate { ids.contains($0.dayID) && $0.completedAt != nil }
        )
        let done = Set(((try? context.fetch(descriptor)) ?? []).map(\.dayID))
        let letters = Calendar.current.veryShortWeekdaySymbols
        return days.map { each in
            WeekMark(
                id: each.id,
                letter: letters[(each.weekday(in: zone) - 1) % letters.count],
                done: done.contains(each.id),
                isToday: each == day
            )
        }
    }
}

/// The last seven practice days: a filled square for a finished day, an outline for the rest.
struct WeekStrip: View {
    let marks: [WeekMark]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LAST 7 DAYS")
                .font(Theme.label())
                .tracking(1.5)
                .foregroundStyle(Theme.muted)
            HStack(spacing: 0) {
                ForEach(marks) { mark in
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(mark.done ? Theme.accent : Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 2)
                                    .strokeBorder(mark.done ? Theme.accent : Theme.rule, lineWidth: Theme.hairline)
                            )
                            .frame(width: 18, height: 18)
                        Text(mark.letter)
                            .font(Theme.label())
                            .foregroundStyle(mark.isToday ? Theme.ink : Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement()
                    .accessibilityLabel("\(mark.id), \(mark.done ? "done" : "not done")")
                }
            }
        }
        .padding(.top, 32)
    }
}
