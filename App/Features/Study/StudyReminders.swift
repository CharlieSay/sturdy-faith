import Foundation
import Study
import UserNotifications

/// Local notifications for study. Text is always generic: no lesson, course or note content.
enum StudyReminders {
    enum Outcome: Equatable {
        case scheduled
        case denied
        case failed
    }

    private static let slotIDs = StudySlotSchedule.standard.weekdays.map { "study.slot.\($0)" }
    private static let timerID = "study.timer"

    /// Asks for permission (only the first time iOS shows a prompt) and schedules the
    /// Tue/Wed/Thu 09:00 reminders. Calendar triggers follow local wall-clock time, so clock changes are safe.
    static func enableSlots() async -> Outcome {
        let center = UNUserNotificationCenter.current()
        do {
            guard try await center.requestAuthorization(options: [.alert, .sound]) else { return .denied }
            center.removePendingNotificationRequests(withIdentifiers: slotIDs)
            let triggers = StudySlotSchedule.standard.repeatingTriggers
            for (id, components) in zip(slotIDs, triggers) {
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
                try await center.add(request(id: id, title: "Study slot", trigger: trigger))
            }
            return .scheduled
        } catch {
            return .failed
        }
    }

    static func disableSlots() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: slotIDs)
    }

    /// A nudge when the session timer ends while the app is in the background.
    /// Never prompts for permission mid-session: only schedules if already allowed.
    static func scheduleTimerEnd(after seconds: TimeInterval) async {
        let center = UNUserNotificationCenter.current()
        guard seconds > 0, await center.notificationSettings().authorizationStatus == .authorized else { return }
        // The session may have finished while the settings were being read.
        guard !Task.isCancelled else { return }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await center.add(request(id: timerID, title: "Study timer done", trigger: trigger))
    }

    static func cancelTimerEnd() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [timerID])
        center.removeDeliveredNotifications(withIdentifiers: [timerID])
    }

    private static func request(id: String, title: String, trigger: UNNotificationTrigger) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.sound = .default
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }
}
