import Foundation
import PracticeGate

/// Pure. The prayer step's state: phase, wall-clock elapsed time and voiced seconds.
///
/// Rules:
/// - Elapsed time runs only while `phase == .listening` (the mic is live). It is wall-clock, so it
///   keeps counting with the screen locked.
/// - Voiced seconds count only while listening AND no other audio is playing.
/// - Elapsed time keeps running while other audio plays (praying over worship music still counts
///   towards the 5 minutes); only the voice evidence pauses.
/// - Interruptions stop the clock and keep everything so far.
/// - The step passes by `PrayerCheck` (PracticeGate), the one home of the 5-minute rule.
///
/// Every transition returns a new value.
public struct PrayerSession: Sendable, Equatable {
    public enum Phase: Sendable, Equatable {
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

    public private(set) var phase: Phase = .idle
    public private(set) var otherAudioPlaying = false
    private var elapsedBefore: TimeInterval
    private var runningSince: Date?
    private var voice: VoicedTimeAccumulator

    /// Seeds from what's already stored for the day, so a second visit carries on.
    public init(elapsedSeconds: TimeInterval = 0, voicedSeconds: Double = 0) {
        elapsedBefore = max(0, elapsedSeconds)
        voice = VoicedTimeAccumulator(seconds: voicedSeconds)
    }

    /// Voice windows count only now.
    public var isCounting: Bool { phase == .listening && !otherAudioPlaying }
    /// The microphone should be live (and the "Listening" indicator on).
    public var micIsLive: Bool { phase == .listening }
    public var voicedSeconds: Double { voice.seconds }

    /// Wall-clock seconds spent listening, including any time carried over from earlier visits.
    public func elapsed(at now: Date) -> TimeInterval {
        guard let runningSince else { return elapsedBefore }
        return elapsedBefore + max(0, now.timeIntervalSince(runningSince))
    }

    /// Judged on whole seconds, exactly as the stored record is judged.
    public func hasPassed(at now: Date) -> Bool {
        PrayerCheck.verdict(elapsedSeconds: Int(elapsed(at: now))).passed
    }

    /// Seconds still to pray before the step passes. Zero once passed.
    public func remaining(at now: Date) -> TimeInterval {
        max(0, TimeInterval(PrayerCheck.minimumSeconds) - elapsed(at: now))
    }

    /// Start, resume after a pause, or resume after an interruption.
    public func listening(at now: Date) -> PrayerSession {
        guard phase != .listening else { return self }
        var next = self
        next.phase = .listening
        next.runningSince = now
        return next
    }

    /// Stops the clock and moves to a non-listening phase, keeping everything so far.
    public func halted(_ phase: Phase, at now: Date) -> PrayerSession {
        precondition(phase != .listening, "Use listening(at:) to start")
        var next = self
        next.elapsedBefore = elapsed(at: now)
        next.runningSince = nil
        next.phase = phase
        return next
    }

    /// An interruption ended. Resume only if the system says so and the mic came back.
    public func interruptionEnded(resumed: Bool, at now: Date) -> PrayerSession {
        guard phase == .interrupted else { return self }
        return resumed ? listening(at: now) : halted(.awaitingResume, at: now)
    }

    /// Other audio started or stopped. Pauses voice counting only, never the clock.
    public func withOtherAudio(_ playing: Bool) -> PrayerSession {
        var next = self
        next.otherAudioPlaying = playing
        return next
    }

    /// Applies one detector decision. Counted only while `isCounting`.
    public func recording(_ window: VoiceWindow) -> PrayerSession {
        var next = self
        next.voice = voice.adding(window, counting: isCounting)
        return next
    }
}
