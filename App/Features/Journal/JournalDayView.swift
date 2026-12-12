import SwiftUI

/// One practice day in full: the passage, each step and when it passed, and the whole response.
/// Response text is private content: never log it.
struct JournalDayView: View {
    let record: PracticeRecord
    let currentYear: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(DayLabel.text(for: record.dayID, currentYear: currentYear)).sectionLabel()
                    Text(record.readReference ?? "No passage read")
                        .font(Theme.serif(.largeTitle, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                }
                .padding(.bottom, 24)

                Hairline()
                ForEach(steps, id: \.title) { step in
                    StepLine(step: step)
                    Hairline()
                }

                if let response = record.responseText, record.responseAcceptedAt != nil {
                    Text("Response").sectionLabel()
                        .padding(.top, 32)
                        .padding(.bottom, 12)
                    Text(response)
                        .font(Theme.serif(.title3))
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(6)
                        .textSelection(.enabled)
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 16)
        }
        .paperScreen()
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var steps: [StepLine.Step] {
        [
            .init(title: "Read", passedAt: record.readAt, detail: nil),
            .init(title: "Pray", passedAt: record.prayerPassedAt, detail: prayerDetail),
            .init(title: "Questions", passedAt: record.questionsPassedAt, detail: nil),
            .init(title: "Response", passedAt: record.responseAcceptedAt, detail: nil),
        ]
    }

    private var prayerDetail: String? {
        guard record.prayerElapsedSeconds > 0 else { return nil }
        let minutes = record.prayerElapsedSeconds / 60
        return minutes == 1 ? "1 min" : "\(minutes) min"
    }
}

private struct StepLine: View {
    struct Step {
        let title: String
        let passedAt: Date?
        let detail: String?
    }

    let step: Step

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(step.title)
                .font(Theme.serif(.title3))
                .foregroundStyle(step.passedAt == nil ? Theme.muted : Theme.ink)
            Spacer()
            if let detail = step.detail {
                Text(detail).sectionLabel()
                    .padding(.trailing, 12)
            }
            Text(step.passedAt.map { $0.formatted(date: .omitted, time: .shortened) } ?? "not done")
                .sectionLabel(step.passedAt == nil ? Theme.muted : Theme.accent)
        }
        .padding(.vertical, 14)
    }
}
