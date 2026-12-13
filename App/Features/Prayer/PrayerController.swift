import AVFAudio
import Foundation
import Observation
import PrayerTiming
import SwiftData

/// Something Charlie should know that isn't the phase itself.
enum PrayerNotice: Equatable {
    case micDenied
    case micFailed
}

/// Runs the prayer step: drives the Voice Meter, keeps `PrayerSession`, and writes only numbers
/// (elapsed seconds, voiced seconds, passed-at) to the day's `PracticeRecord`.
/// Saves every few seconds while running and on every stop, so a kill loses at most a few seconds.
@MainActor
@Observable
final class PrayerController {
    /// Seconds between saves while the step is open.
    static let saveEvery = 5

    private(set) var session: PrayerSession
    private(set) var now = Date.now
    private(set) var notice: PrayerNotice?
    private(set) var saveFailing = false
    private(set) var detector: VoiceDetector?

    @ObservationIgnored private let record: PracticeRecord
    @ObservationIgnored private let meter = VoiceMeter()
    /// Consumes `meter.events` for the controller's whole life and is never cancelled: cancelling
    /// an `AsyncStream` iteration terminates the stream, and the meter has only the one stream.
    /// It ends when the meter is freed (its deinit finishes the stream). Events that arrive while
    /// the mic is off are harmless: `handle` ignores them or, for voice windows, doesn't count them.
    @ObservationIgnored private var eventsTask: Task<Void, Never>?
    @ObservationIgnored private var tickTask: Task<Void, Never>?
    @ObservationIgnored private var ticksSinceSave = 0

    /// No side effects: SwiftUI may create this without showing the view.
    init(record: PracticeRecord) {
        self.record = record
        session = PrayerSession(
            elapsedSeconds: TimeInterval(record.prayerElapsedSeconds),
            voicedSeconds: Double(record.voicedSeconds)
        )
    }

    var elapsed: TimeInterval { session.elapsed(at: now) }
    var remaining: TimeInterval { session.remaining(at: now) }
    var hasPassed: Bool { record.prayerPassedAt != nil || session.hasPassed(at: now) }

    // MARK: - Charlie's actions (foreground taps only)

    /// Start, or resume after a pause or an interruption.
    func startTapped() async {
        guard await AVAudioApplication.requestRecordPermission() else {
            notice = .micDenied
            return
        }
        guard !Task.isCancelled, session.phase != .timer, session.phase != .listening, startMeter() else { return }
        notice = nil
        session = session.listening(at: .now)
        refreshOtherAudio()
        beginLoops()
    }

    func startTimer() {
        notice = nil
        session = session.listening(at: .now, microphone: false)
        beginLoops()
    }

    func pauseTapped() {
        halt(.paused, deactivate: true)
    }

    /// Stops the mic, saves, and stops the clock tick. Also called when the screen goes away.
    /// The events consumer keeps running (see `eventsTask`) so a later Resume still hears the meter.
    /// Listening and interrupted both become paused, so no late meter event can restart the mic
    /// after Charlie has left (the restart paths require `.listening` or `.interrupted`).
    func finish() {
        let stopped: PrayerSession.Phase = switch session.phase {
        case .listening, .timer, .interrupted: .paused
        case .idle, .paused, .awaitingResume: session.phase
        }
        halt(stopped, deactivate: true)
        tickTask?.cancel()
        tickTask = nil
    }

    // MARK: - Meter events

    private func handle(_ event: VoiceMeterEvent) {
        switch event {
        case .window(let window):
            session = session.recording(window)
        case .detector(let detector):
            self.detector = detector
        case .interruptionBegan:
            guard session.phase == .listening else { return }
            halt(.interrupted, deactivate: false)
        case .interruptionEnded(let shouldResume):
            guard session.phase == .interrupted else { return }
            // Restarts the mic without a tap, on purpose: this only runs inside a session Charlie
            // started with a tap (phase is .interrupted, never .idle), and `finish` turns .interrupted
            // into .paused when he leaves the screen, so it can't happen after that.
            let resumed = shouldResume && startMeter()
            session = session.interruptionEnded(resumed: resumed, at: .now)
            persist(at: .now)
        case .engineStopped, .mediaServicesReset:
            restartIfListening()
        case .otherAudioMayHaveChanged:
            refreshOtherAudio()
        }
    }

    /// Restarts the mic without a tap, on purpose: only while `.listening`, i.e. inside a session
    /// Charlie started with a tap, and never after he leaves the screen (`finish` pauses first).
    private func restartIfListening() {
        guard session.phase == .listening, !startMeter() else { return }
        session = session.halted(.awaitingResume, at: .now)
        persist(at: .now)
    }

    // MARK: - Loops

    private func beginLoops() {
        if eventsTask == nil {
            let events = meter.events
            eventsTask = Task { [weak self] in
                for await event in events {
                    self?.handle(event)
                }
            }
        }
        if tickTask == nil {
            tickTask = Task { [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(1))
                    self?.tick()
                }
            }
        }
    }

    private func tick() {
        let date = Date.now
        now = date
        refreshOtherAudio()
        ticksSinceSave += 1
        let justPassed = record.prayerPassedAt == nil && session.hasPassed(at: date)
        if justPassed || ticksSinceSave >= Self.saveEvery {
            persist(at: date)
        }
    }

    // MARK: - Helpers

    /// Starts the meter. Returns false (and sets a notice) if the mic couldn't start.
    private func startMeter() -> Bool {
        do {
            try meter.start()
            return true
        } catch {
            notice = .micFailed
            return false
        }
    }

    private func halt(_ phase: PrayerSession.Phase, deactivate: Bool) {
        meter.stop(deactivate: deactivate)
        let date = Date.now
        if session.phase != phase {
            session = session.halted(phase, at: date)
        }
        now = date
        persist(at: date)
    }

    private func refreshOtherAudio() {
        guard session.micIsLive else { return }
        let playing = meter.isOtherAudioPlaying
        if playing != session.otherAudioPlaying {
            session = session.withOtherAudio(playing)
        }
    }

    /// Writes numbers only. Never lowers a stored value. Marks the step passed at >= 5:00.
    private func persist(at date: Date) {
        ticksSinceSave = 0
        let elapsed = Int(session.elapsed(at: date))
        let voiced = Int(session.voicedSeconds)
        if elapsed > record.prayerElapsedSeconds { record.prayerElapsedSeconds = elapsed }
        if voiced > record.voicedSeconds { record.voicedSeconds = voiced }
        if record.prayerPassedAt == nil, session.hasPassed(at: date) {
            record.prayerPassedAt = date
            record.completeIfReady(at: date)
        }
        guard let context = record.modelContext, context.hasChanges else { return }
        do {
            try context.save()
            saveFailing = false
        } catch {
            // Likely the store is locked (data protection) while the screen is locked. Values
            // stay in memory and the next tick or stop retries. No error detail is logged.
            saveFailing = true
        }
    }
}
