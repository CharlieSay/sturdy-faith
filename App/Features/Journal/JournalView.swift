import SwiftData
import SwiftUI

/// Looks back over past practice days: the date, the passage read and the response written.
/// Reads only what the practice steps already stored; writes nothing.
/// Response text is private content: never log it.
struct JournalView: View {
    @Query(
        filter: #Predicate<PracticeRecord> { $0.readAt != nil || $0.prayerElapsedSeconds > 0 || $0.responseAcceptedAt != nil },
        sort: \PracticeRecord.dayID,
        order: .reverse
    )
    private var days: [PracticeRecord]

    private let currentYear = Calendar.current.component(.year, from: .now)

    var body: some View {
        List {
            Group {
                header
                    .listRowSeparator(.hidden, edges: .top)
                if days.isEmpty {
                    Text("Nothing here yet. Each day you read, pray or respond shows up here.")
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
                ForEach(days) { record in
                    NavigationLink {
                        JournalDayView(record: record, currentYear: currentYear)
                    } label: {
                        JournalRow(record: record, currentYear: currentYear)
                    }
                }
            }
            .paperRow()
        }
        .listStyle(.plain)
        .paperScreen()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(days.count == 1 ? "1 day" : "\(days.count) days").sectionLabel()
            Text("Journal")
                .font(Theme.serif(.largeTitle, weight: .semibold))
                .foregroundStyle(Theme.ink)
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
    }
}

/// One past day in the list: date and progress, passage, the start of the response.
private struct JournalRow: View {
    let record: PracticeRecord
    let currentYear: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(DayLabel.text(for: record.dayID, currentYear: currentYear)).sectionLabel()
                Spacer()
                Text(record.completedAt == nil ? "\(record.stepsDone) / 3" : "done")
                    .sectionLabel(record.completedAt == nil ? Theme.muted : Theme.accent)
            }
            Text(record.passageLabel ?? "No passage read")
                .font(Theme.serif(.title3))
                .foregroundStyle(record.readReference == nil ? Theme.muted : Theme.ink)
            if let response = record.responseText, record.responseAcceptedAt != nil {
                Text(response)
                    .font(Theme.serif(.body))
                    .foregroundStyle(Theme.muted)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, 8)
    }
}
