import FaithModels
import SwiftData
import SwiftUI

/// The four-step practice for one practice day. Steps run in any order.
/// `TodayTab` decides which day that is and rebuilds this view when it changes.
struct TodayView: View {
    let day: PracticeDay

    @Environment(\.modelContext) private var context
    @State private var record: PracticeRecord?
    @State private var reference: PassageReference?
    @State private var opening: Verse?
    @State private var week: [WeekMark] = []
    @State private var loadFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TodayHeader(day: day, reference: reference, record: record)
                if let opening {
                    OpeningVerse(verse: opening)
                }
                if let record {
                    steps(for: record)
                    WeekStrip(marks: week)
                } else if loadFailed {
                    Text("Couldn't open today's practice.")
                        .font(Theme.serif(.body))
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 24)
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.top, 32)
        }
        .background(Theme.paper)
        .toolbar(.hidden, for: .navigationBar)
        .task(id: day) { load() }
    }

    @ViewBuilder
    private func steps(for record: PracticeRecord) -> some View {
        Hairline()
        StepRow(number: 1, title: "Read", detail: passageName, done: record.readAt != nil) {
            ReadingStepView(record: record)
        }
        StepRow(number: 2, title: "Pray", detail: "Five minutes aloud", done: record.prayerPassedAt != nil) {
            PrayerStepView(record: record)
        }
        StepRow(number: 3, title: "Questions", detail: "On what you read", done: record.questionsPassedAt != nil) {
            QuestionsStepView(record: record)
        }
        StepRow(number: 4, title: "Response", detail: "In your own words", done: record.responseAcceptedAt != nil) {
            ResponseStepView(record: record)
        }
    }

    private var passageName: String {
        reference.map { "\($0.bookName) \($0.chapter)" } ?? "Today's chapter"
    }

    private func load() {
        do {
            record = try PracticeRecord.forDay(day.id, in: context)
            loadFailed = false
        } catch {
            record = nil
            loadFailed = true
        }
        reference = try? TodaysPassage.reference(for: day, context: context)
        opening = (try? TodaysPassage.bsb(for: day, context: context))?.verses.first
        week = WeekMark.week(endingOn: day, context: context)
    }
}

private struct TodayHeader: View {
    let day: PracticeDay
    let reference: PassageReference?
    let record: PracticeRecord?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(dateLine)
                .font(Theme.label())
                .tracking(1.5)
                .foregroundStyle(Theme.muted)
            Text(reference.map { "\($0.bookName) \($0.chapter)" } ?? "Today")
                .font(Theme.serif(.largeTitle, weight: .semibold))
                .foregroundStyle(Theme.ink)
            if let record {
                Text(progress(for: record))
                    .font(Theme.label(.footnote))
                    .foregroundStyle(record.completedAt == nil ? Theme.muted : Theme.accent)
            }
        }
        .padding(.bottom, 28)
    }

    private func progress(for record: PracticeRecord) -> String {
        record.completedAt == nil ? "\(record.stepsDone) / 4" : "4 / 4  done for today"
    }

    /// The practice day's own date ("THU 10 DEC"), not the wall clock: before 04:00 they differ.
    private var dateLine: String {
        let parse = Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()
        guard let date = try? Date(day.id, strategy: parse) else { return day.id }
        var style = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        style.timeZone = .gmt
        return date.formatted(style).uppercased()
    }
}

/// The first verse of today's chapter, from the bundled BSB.
private struct OpeningVerse: View {
    let verse: Verse

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verse.text)
                .font(Theme.serif(.title3).italic())
                .foregroundStyle(Theme.ink)
                .lineSpacing(4)
                .lineLimit(4)
            Text("V.\(verse.number)  BSB")
                .font(Theme.label())
                .tracking(1.5)
                .foregroundStyle(Theme.muted)
        }
        .padding(.leading, 16)
        .overlay(alignment: .leading) {
            Rectangle().fill(Theme.accent).frame(width: 2)
        }
        .padding(.bottom, 28)
    }
}

private struct StepRow<Destination: View>: View {
    let number: Int
    let title: String
    let detail: String
    let done: Bool
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text(String(format: "%02d", number))
                    .font(Theme.label(.footnote))
                    .foregroundStyle(done ? Theme.accent : Theme.muted)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(Theme.serif(.title2))
                        .foregroundStyle(done ? Theme.muted : Theme.ink)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                Text(done ? "done" : "")
                    .font(Theme.label())
                    .foregroundStyle(Theme.accent)
            }
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(done ? "done" : "not done")")
        Hairline()
    }
}
