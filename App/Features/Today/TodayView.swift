import FaithModels
import SwiftData
import SwiftUI

struct TodayView: View {
    let day: PracticeDay

    @Environment(\.modelContext) private var context
    @State private var record: PracticeRecord?
    @State private var passage: Passage?
    @State private var week: [WeekMark] = []
    @State private var loadFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(DayLabel.text(for: day.id)).sectionLabel()
                if loadFailed {
                    Button("Try opening today again", action: load)
                        .buttonStyle(OutlineButtonStyle())
                } else if let record, let passage {
                    practice(record, passage)
                } else {
                    ProgressView("Opening today…")
                }
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 32)
        }
        .paperScreen()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: load)
    }

    @ViewBuilder
    private func practice(_ record: PracticeRecord, _ passage: Passage) -> some View {
        Text(record.passageLabel ?? passage.reference.description)
            .font(Theme.serif(.largeTitle, weight: .semibold))
            .foregroundStyle(Theme.ink)
            .padding(.top, 10)
        if let response = record.responseText {
            Text(response)
                .font(Theme.serif(.title2))
                .lineSpacing(5)
                .foregroundStyle(Theme.accent)
                .padding(.top, 18)
        }
        if let verse = passage.verses.first(where: { $0.number == record.verseNumber }) ?? passage.verses.first {
            VStack(alignment: .leading, spacing: 8) {
                Text(verse.text).font(Theme.serif(.title3).italic()).lineSpacing(4)
                Text("V.\(verse.number)  BSB").sectionLabel()
            }
            .foregroundStyle(Theme.ink)
            .padding(.leading, 16)
            .overlay(alignment: .leading) { Rectangle().fill(Theme.accent).frame(width: 2) }
            .padding(.vertical, 26)
        }

        Hairline()
        StepRow(number: 1, title: "Read", detail: record.readAt == nil ? "Choose a verse" : passage.reference.description, done: record.readAt != nil) {
            ReadingStepView(record: record, day: day)
        }
        StepRow(number: 2, title: "Pray", detail: "Five minutes", done: record.prayerPassedAt != nil) {
            PrayerStepView(record: record)
        }
        if record.readAt != nil && record.responseAcceptedAt == nil {
            StepRow(number: 3, title: "Respond", detail: "One thing you’ll do today", done: false) {
                ResponseStepView(record: record, day: day, passage: passage)
            }
        }
        WeekStrip(marks: week)
        Link(destination: URL(string: "https://my.theosu.ca/programs/books-of-the-bible")!) {
            HStack {
                Text("TheosU · Books of the Bible")
                Spacer()
                Image(systemName: "arrow.up.right")
            }
            .font(.subheadline)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .padding(.top, 14)
    }

    private func load() {
        do {
            let current = try PracticeRecord.forDay(day.id, in: context)
            let chapter = try TodaysPassage.bsb(for: day, context: context)
            record = current
            passage = chapter
            week = WeekMark.week(endingOn: day, context: context)
            loadFailed = false
        } catch {
            loadFailed = true
        }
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
