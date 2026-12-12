import Study
import SwiftData
import SwiftUI

/// The TheosU track: next lesson, hand-ticked lesson list, slot reminders and the session.
/// Separate from the daily practice: nothing here touches PracticeRecord.
struct StudyHomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query private var ticks: [LessonTick]
    @Query(sort: \StudySessionRecord.startedAt) private var sessions: [StudySessionRecord]
    @AppStorage("study.remindersOn") private var remindersOn = false
    @State private var activeSession: SessionStart?
    @State private var message: String?

    private let course = StudyCourse.booksOfTheBible

    private var courseTicks: [LessonTick] { ticks.filter { $0.courseID == course.id } }
    private var ticked: Set<Int> { Set(courseTicks.map(\.lessonNumber)) }
    private var nextLesson: Int? { course.nextLesson(ticked: ticked) }

    var body: some View {
        List {
            Group {
            nextLessonSection
            remindersSection
            Section {
                ForEach(Array(course.lessons), id: \.self) { lesson in
                    LessonRow(lesson: lesson, tickedAt: tickDate(lesson)) { toggle(lesson) }
                }
            } header: {
                Text("Lessons").sectionLabel()
            }
            }
            .paperRow()
        }
        .listStyle(.plain)
        .paperScreen()
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $activeSession) { start in
            NavigationStack { StudySessionView(start: start, course: course) }
        }
        .task(id: remindersOn) { await syncReminders() }
    }

    private var nextLessonSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Text("TheosU · \(course.title)").sectionLabel()
                Text(nextLesson.map { "Lesson \($0)" } ?? "All lessons ticked")
                    .font(Theme.serif(.largeTitle, weight: .semibold))
                    .foregroundStyle(Theme.ink)
            }
            .padding(.top, 24)
            .listRowSeparator(.hidden, edges: .top)
            Button("Open in TheosU") {
                openURL(nextLesson.flatMap(course.url(forLesson:)) ?? course.url)
            }
            .foregroundStyle(Theme.accent)
            Button("Start 30-minute session") { startSession() }
                .buttonStyle(PrimaryButtonStyle())
                .listRowSeparator(.hidden)
        } footer: {
            Text(progressText).monospacedDigit().foregroundStyle(Theme.muted)
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle("Remind me Tue, Wed, Thu at 09:00", isOn: $remindersOn)
        } footer: {
            if let message { Text(message) }
        }
    }

    private var progressText: String {
        let zone = PracticeClock.timeZone
        let week = StudyWeek.containing(.now, in: zone).count(of: courseTicks.map(\.tickedAt), in: zone)
        let next = StudySlotSchedule.standard.nextSlot(after: .now, in: zone)
        let slot = next.formatted(.dateTime.weekday(.abbreviated).hour().minute())
        return "Self-reported: \(course.tickedCount(ticked)) of \(course.lessonCount) ticked, \(week) this week. Next slot \(slot)."
    }

    private func tickDate(_ lesson: Int) -> Date? {
        courseTicks.first { $0.lessonNumber == lesson }?.tickedAt
    }

    private func toggle(_ lesson: Int) {
        do {
            if let existing = courseTicks.first(where: { $0.lessonNumber == lesson }) {
                context.delete(existing)
            } else {
                try LessonTick.tick(lesson, course: course, at: .now, in: context)
            }
            try context.save()
            message = nil
        } catch {
            message = "Couldn't save that tick. Try again."
        }
    }

    private func startSession() {
        activeSession = SessionStart(
            lessonNumber: nextLesson,
            pastNotes: sessions.filter { $0.courseID == course.id }.map(\.note),
            rotation: sessions.count
        )
    }

    private func syncReminders() async {
        guard remindersOn else {
            StudyReminders.disableSlots()
            return
        }
        switch await StudyReminders.enableSlots() {
        case .scheduled: message = nil
        case .denied: message = "Notifications are off for this app in Settings."
        case .failed: message = "Couldn't set the reminders. Try again."
        }
    }
}

/// What a session needs when it opens. Notes are plain value copies.
struct SessionStart: Identifiable {
    let id = UUID()
    let lessonNumber: Int?
    let pastNotes: [StudyNote]
    let rotation: Int
}

private struct LessonRow: View {
    let lesson: Int
    let tickedAt: Date?
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack {
                Text("Lesson \(lesson)")
                    .font(Theme.serif(.body))
                    .foregroundStyle(tickedAt == nil ? Theme.ink : Theme.muted)
                Spacer()
                if let tickedAt {
                    Text(tickedAt, format: .dateTime.day().month(.abbreviated))
                        .sectionLabel(Theme.accent)
                }
                RoundedRectangle(cornerRadius: 2)
                    .fill(tickedAt == nil ? Color.clear : Theme.accent)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .strokeBorder(tickedAt == nil ? Theme.rule : Theme.accent, lineWidth: Theme.hairline)
                    )
                    .frame(width: 16, height: 16)
            }
        }
        .accessibilityLabel("Lesson \(lesson)")
        .accessibilityValue(tickedAt == nil ? "Not done" : "Done")
        .accessibilityHint("Ticks or unticks the lesson")
    }
}
