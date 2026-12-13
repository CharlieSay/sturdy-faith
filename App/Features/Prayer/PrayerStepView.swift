import PrayerTiming
import SwiftUI

/// The prayer step: pray aloud for at least 5 minutes; the app counts the seconds a voice is heard.
/// Nothing is recorded or transcribed. The "Listening" line is on whenever the mic is live.
///
/// The parent builds this view on every re-evaluation (it's a navigation destination), so the
/// controller is made once, when the screen first appears, rather than in `init`.
struct PrayerStepView: View {
    let record: PracticeRecord
    @State private var controller: PrayerController?
    @State private var showingList = false

    var body: some View {
        Group {
            if let controller {
                PrayerStepScreen(controller: controller)
            } else {
                // Gives the Group a child to carry `onAppear` before the controller exists.
                Color.clear
            }
        }
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Pray")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("List") { showingList = true }
            }
        }
        // A sheet, not a pushed screen: leaving this screen would end the prayer session.
        .sheet(isPresented: $showingList) { PrayerListView() }
        .onAppear {
            if controller == nil { controller = PrayerController(record: record) }
        }
    }
}

private struct PrayerStepScreen: View {
    let controller: PrayerController
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            ListeningIndicator(isLive: controller.session.micIsLive)
            Spacer(minLength: 0)
            timer
            if let message = statusMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            PrayerListGlance()
            Spacer(minLength: 0)
            controls
        }
        .padding(.horizontal, Theme.margin)
        .padding(.vertical)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .paperScreen()
        .onDisappear { controller.finish() }
    }

    private var timer: some View {
        VStack(spacing: 8) {
            Text(Self.clock(controller.elapsed))
                .font(.system(size: 76, weight: .light, design: .serif))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .accessibilityLabel("Prayed for \(Self.clock(controller.elapsed))")
            Text(progressLine)
                .sectionLabel()
            Text("Voice \(Self.clock(controller.session.voicedSeconds))")
                .font(Theme.label(.callout))
                .foregroundStyle(Theme.ink)
                .accessibilityLabel("Voice counted for \(Self.clock(controller.session.voicedSeconds))")
            if controller.detector == .energyFallback {
                Text("Voice measured by loudness only")
                    .font(.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            Button {
                primaryAction()
            } label: {
                Text(primaryTitle)
            }
            .buttonStyle(PrimaryButtonStyle())

            if controller.notice != nil {
                Button("Continue without microphone") { controller.startTimer() }
                    .buttonStyle(OutlineButtonStyle())
            }
            if controller.session.phase != .idle {
                Button("Finish") {
                    controller.finish()
                    dismiss()
                }
                .buttonStyle(OutlineButtonStyle())
            }
        }
    }

    // MARK: - Text

    private var primaryTitle: String {
        switch controller.session.phase {
        case .idle: "Start"
        case .timer, .listening: "Pause"
        case .paused, .interrupted, .awaitingResume: "Resume"
        }
    }

    private var progressLine: String {
        if controller.hasPassed { return "5 minutes reached" }
        return "\(Self.clock(controller.remaining)) to go"
    }

    private var statusMessage: String? {
        switch controller.notice {
        case .micDenied:
            return "Microphone access is off. You can still use the timer."
        case .micFailed:
            return "Couldn't start the microphone. Try again."
        case nil:
            break
        }
        if controller.saveFailing { return "Not saved yet. It'll keep trying." }
        switch controller.session.phase {
        case .timer: return "Timer only"
        case .idle:
            return "Pray aloud. Nothing is recorded or stored, only how long a voice is heard."
        case .listening:
            return controller.session.otherAudioPlaying
                ? "Other audio is playing. Voice isn't counted until it stops."
                : nil
        case .paused:
            return "Paused. Your minutes so far are kept."
        case .interrupted:
            return "Interrupted. Your minutes so far are kept."
        case .awaitingResume:
            return "Interruption over. Tap Resume to carry on."
        }
    }

    private func primaryAction() {
        switch controller.session.phase {
        case .timer, .listening:
            controller.pauseTapped()
        case .idle, .paused, .interrupted, .awaitingResume:
            // From .interrupted this is a manual resume, in case the system never recommends one.
            // If the call is still going, the session won't activate and a notice shows.
            Task { await controller.startTapped() }
        }
    }

    private static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

/// Always-visible microphone state. Red dot + "Listening" while the mic is live.
private struct ListeningIndicator: View {
    let isLive: Bool

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isLive ? Color.red : Theme.rule)
                .frame(width: 8, height: 8)
            Text(isLive ? "Listening" : "Microphone off")
                .sectionLabel(isLive ? Color.red : Theme.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isLive ? "Microphone listening" : "Microphone off")
    }
}
