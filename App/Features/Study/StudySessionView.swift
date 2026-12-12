import Study
import SwiftData
import SwiftUI

/// One study session: recall questions, then the 30-minute timer, then the four prompts.
struct StudySessionView: View {
    let start: SessionStart
    let course: StudyCourse

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var phase = Phase.recall
    @State private var startedAt = Date.now
    @State private var endedAt: Date?
    @State private var confirmDiscard = false
    @State private var saveFailed = false
    /// The pending "timer done" scheduling, so cancelling can wait for it to finish first.
    @State private var timerNotice: Task<Void, Never>?

    enum Phase {
        case recall, timing, notes
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .paperScreen()
            .tint(Theme.accent)
            .navigationTitle(start.lessonNumber.map { "Lesson \($0)" } ?? "Study")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        if phase == .notes { confirmDiscard = true } else { close() }
                    }
                }
            }
            .confirmationDialog("Discard this session?", isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button("Discard", role: .destructive) { close() }
            }
            .alert("Couldn't save the session. Try again.", isPresented: $saveFailed) {}
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .recall:
            RecallStepView(notes: start.pastNotes, rotation: start.rotation) { beginTimer() }
        case .timing:
            StudyTimerView(startedAt: startedAt, courseURL: course.url) { finishTimer() }
        case .notes:
            SessionNotesView(lessonNumber: start.lessonNumber) { answers, tickLesson in
                save(answers, tickLesson: tickLesson)
            }
        }
    }

    private func beginTimer() {
        startedAt = .now
        phase = .timing
        let seconds = TimeInterval(StudyTimer.standard.plannedSeconds)
        timerNotice = Task { await StudyReminders.scheduleTimerEnd(after: seconds) }
    }

    private func finishTimer() {
        endedAt = .now
        cancelTimerNotice()
        phase = .notes
    }

    private func close() {
        cancelTimerNotice()
        dismiss()
    }

    /// Removes the "timer done" notification only after any scheduling has finished,
    /// so a slow schedule can't land after the removal and leave a stale notification.
    private func cancelTimerNotice() {
        let pending = timerNotice
        timerNotice = nil
        pending?.cancel()
        StudyReminders.cancelTimerEnd()
        guard let pending else { return }
        Task {
            await pending.value
            StudyReminders.cancelTimerEnd()
        }
    }

    private func save(_ answers: SessionAnswers, tickLesson: Bool) {
        let now = Date.now
        let record = StudySessionRecord(
            courseID: course.id,
            lessonNumber: start.lessonNumber,
            startedAt: startedAt,
            durationSeconds: StudyTimer.standard.durationSeconds(startedAt: startedAt, endedAt: endedAt ?? now),
            savedAt: now,
            answers: answers
        )
        do {
            context.insert(record)
            if tickLesson, let lesson = start.lessonNumber {
                try LessonTick.tick(lesson, course: course, at: now, in: context)
            }
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            saveFailed = true
        }
    }
}

/// The countdown. Derived from the start time, so it stays right after the app is suspended.
private struct StudyTimerView: View {
    let startedAt: Date
    let courseURL: URL
    let onFinish: () -> Void

    @Environment(\.openURL) private var openURL
    private let timer = StudyTimer.standard

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = timer.remaining(startedAt: startedAt, now: context.date)
            VStack(spacing: 24) {
                Spacer()
                Text(Duration.seconds(remaining).formatted(.time(pattern: .minuteSecond)))
                    .font(.system(size: 64, weight: .light, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                Text(remaining == 0 ? "Time's up." : "Watch the lesson, then write your notes.")
                    .foregroundStyle(Theme.muted)
                Spacer()
                if remaining == 0 {
                    Button("Write notes", action: onFinish)
                        .buttonStyle(PrimaryButtonStyle())
                } else {
                    Button("Open in TheosU") { openURL(courseURL) }
                        .buttonStyle(OutlineButtonStyle())
                    Button("Finish early", action: onFinish)
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.margin)
        }
    }
}
