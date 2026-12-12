import Foundation

/// Pure. The prayer step's state: phase, wall-clock elapsed time and voiced seconds.
///
/// Rules:
/// - Elapsed time runs only while `phase == .listening` (the mic is live). It is wall-clock, so it
///   keeps counting with the screen locked.
/// - Voiced seconds count only while listening AND no other audio is playing.
/// - Elapsed time keeps running while other audio plays (praying over worship music still counts
///   towards the 5 minutes); only the voice evidence pauses.
/// - Interruptions stop the clock and keep everything so far.
///
/// Every transition returns a new value. Candidate for the FaithCore package (with tests).
struct PrayerSession: Sendable, Equatable {
    enum Phase: Sendable, Equatable {
        /// Not started on this visit.
        case idle
        /// Mic live, clock running.
        case listening
        /// Charlie paused.
        case paused
        /// A call, Siri or alarm took the audio session. Waiting for the system.
        case interrupted
        /// The interruption ended without permission to resume, or resuming failed.
        case awaitingResume
    }

    // TODO: use PracticeGate (prayer passes at >= 5:00 elapsed). Kept local so this folder
    // doesn't depend on the package while it's being written.
    static let minimumSeconds: TimeInterval = 300

    private(set) var phase: Phase = .idle
    private(set) var otherAudioPlaying = false
    private var elapsedBefore: TimeInterval
    private var runningSince: Date?
    private var voice: VoicedTimeAccumulator

    /// Seeds from what's already stored for the day, so a second visit carries on.
    init(elapsedSeconds: TimeInterval = 0, voicedSeconds: Double = 0) {
        elapsedBefore = max(0, elapsedSeconds)
        voice = VoicedTimeAccumulator(seconds: voicedSeconds)
    }

    var isCounting: Bool { phase == .listening && !otherAudioPlaying }
    var micIsLive: Bool { phase == .listening }
    var voicedSeconds: Double { voice.seconds }

    func elapsed(at now: Date) -> TimeInterval {
        guard let runningSince else { return elapsedBefore }
        return elapsedBefore + max(0, now.timeIntervalSince(runningSince))
    }

    func hasPassed(at now: Date) -> Bool {
        elapsed(at: now) >= Self.minimumSeconds
    }

    /// Start, resume after a pause, or resume after an interruption.
    func listening(at now: Date) -> PrayerSession {
        guard phase != .listening else { return self }
        var next = self
        next.phase = .listening
        next.runningSince = now
        return next
    }

    /// Stops the clock and moves to a non-listening phase, keeping everything so far.
    func halted(_ phase: Phase, at now: Date) -> PrayerSession {
        precondition(phase != .listening, "Use listening(at:) to start")
        var next = self
        next.elapsedBefore = elapsed(at: now)
        next.runningSince = nil
        next.phase = phase
        return next
    }

    /// An interruption ended. Resume only if the system says so and the mic came back.
    func interruptionEnded(resumed: Bool, at now: Date) -> PrayerSession {
        guard phase == .interrupted else { return self }
        return resumed ? listening(at: now) : halted(.awaitingResume, at: now)
    }

    func withOtherAudio(_ playing: Bool) -> PrayerSession {
        var next = self
        next.otherAudioPlaying = playing
        return next
    }

    func recording(_ window: VoiceWindow) -> PrayerSession {
        var next = self
        next.voice = voice.adding(window, counting: isCounting)
        return next
    }
}
