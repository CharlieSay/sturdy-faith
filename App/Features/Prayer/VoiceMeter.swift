import AVFAudio
import PrayerTiming

/// Which voice detector is running.
enum VoiceDetector: Sendable, Equatable {
    /// SoundAnalysis built-in classifier.
    case classifier
    /// Input-level fallback, if the classifier can't run.
    case energyFallback
}

/// Everything the Voice Meter tells the prayer step. Numbers and states only, never audio.
enum VoiceMeterEvent: Sendable {
    case window(VoiceWindow)
    case detector(VoiceDetector)
    case interruptionBegan
    case interruptionEnded(shouldResume: Bool)
    /// The engine stopped itself (input route or format changed). Restart if still listening.
    case engineStopped
    /// Media services restarted. Every audio object is invalid; rebuild if still listening.
    case mediaServicesReset
    /// Route changed or another app's primary audio started/stopped. Re-check other audio.
    case otherAudioMayHaveChanged
    #if DEBUG
    case debug(ClassifierSnapshot)
    #endif
}

enum VoiceMeterError: Error {
    case sessionUnavailable
    case noInput
    case engineFailed
}

/// Adapter: owns the audio session and engine for the prayer step.
///
/// Session: `.playAndRecord` + `.default` mode, options `.interruptSpokenAudioAndMixWithOthers`
/// and `.allowBluetoothA2DP`. See `categoryOptions` for why.
/// Start it only from a foreground tap: iOS allows background recording only for a session that
/// was activated in the foreground (`audio` background mode is in Info.plist).
@MainActor
final class VoiceMeter {
    /// - `.interruptSpokenAudioAndMixWithOthers`: starting prayer pauses a podcast/sermon app
    ///   (spoken-audio mode) but leaves music alone, and being mixable means another app starting
    ///   audio does not interrupt the mic. That keeps the engine running with the screen locked,
    ///   where restarting it might not be allowed. Other audio is then detected and voice counting
    ///   paused (`isOtherAudioPlaying`).
    /// - `.allowBluetoothA2DP` and NOT `.allowBluetoothHFP`: in the car the iPhone's own mic is
    ///   used and the car stereo stays in normal (A2DP) mode. With HFP the car would switch to
    ///   call mode, drop audio quality and show a "call". Swap to HFP here if the car mic hears
    ///   better on the device check.
    static let categoryOptions: AVAudioSession.CategoryOptions = [
        .interruptSpokenAudioAndMixWithOthers, .allowBluetoothA2DP,
    ]
    /// Tap buffer length. `installAudioTap` accepts 100-400 ms.
    nonisolated static let tapSeconds = 0.2

    let events: AsyncStream<VoiceMeterEvent>
    private let continuation: AsyncStream<VoiceMeterEvent>.Continuation
    private var engine: AVAudioEngine?
    private var pipeline: VoiceAnalysisPipeline?
    private var observers: [any NSObjectProtocol] = []
    private var engineObserver: (any NSObjectProtocol)?
    private var stream = 0

    /// No side effects: SwiftUI may build this view (and so this meter) without showing it.
    init() {
        (events, continuation) = AsyncStream.makeStream(of: VoiceMeterEvent.self, bufferingPolicy: .bufferingNewest(128))
    }

    /// Ends `events`, so the controller's consumer task finishes when the meter goes.
    deinit {
        continuation.finish()
    }

    var isRunning: Bool { engine?.isRunning ?? false }

    /// True while any other app is playing audio. `isOtherAudioPlaying` covers every category
    /// (incl. ambient); `secondaryAudioShouldBeSilencedHint` covers non-mixable primary audio.
    var isOtherAudioPlaying: Bool {
        let session = AVAudioSession.sharedInstance()
        return session.isOtherAudioPlaying || session.secondaryAudioShouldBeSilencedHint
    }

    /// Activates the session and starts listening. Safe to call again after an interruption.
    func start() throws(VoiceMeterError) {
        stopEngine()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: Self.categoryOptions)
            try session.setActive(true)
        } catch {
            throw .sessionUnavailable
        }
        if observers.isEmpty {
            observers = Self.observeSession(posting: continuation)
        }
        try startEngine()
    }

    /// Stops listening. `deactivate` is false after an interruption (the system already did it).
    func stop(deactivate: Bool) {
        stopEngine()
        guard deactivate else { return }
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers = []
        // Lets a paused podcast carry on. Failure only means the session stays active until the
        // app is suspended; the mic itself is already off because the engine has stopped.
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Engine

    private func startEngine() throws(VoiceMeterError) {
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else { throw .noInput }

        stream += 1
        let pipeline = VoiceAnalysisPipeline(format: format, stream: stream, continuation: continuation)
        do {
            try Self.installTap(on: input, format: format, pipeline: pipeline)
            engine.prepare()
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            pipeline.stop()
            throw .engineFailed
        }
        engineObserver = Self.observeEngine(engine, posting: continuation)
        self.engine = engine
        self.pipeline = pipeline
    }

    private func stopEngine() {
        if let engineObserver { NotificationCenter.default.removeObserver(engineObserver) }
        engineObserver = nil
        guard let engine else { return }
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        pipeline?.stop()
        self.engine = nil
        self.pipeline = nil
    }

    /// Nonisolated so the tap closure is not main-actor isolated: it runs on an audio thread.
    private nonisolated static func installTap(
        on input: AVAudioInputNode,
        format: AVAudioFormat,
        pipeline: VoiceAnalysisPipeline
    ) throws {
        let frames = AVAudioFrameCount(format.sampleRate * tapSeconds)
        // Safe to hand `buffer` on without copying here: the tap block "receives copies of the output"
        // (AVAudioNode.h, AVAudioNodeTapBlock) and the iOS 27 `AVReadOnlyAudioPCMBuffer` is a Sendable,
        // escapable value that retains its storage (only `init(unsafeRetaining:)` is @unsafe; borrowed
        // views like `channelData` are the ~Escapable ones). The pipeline copies it off this thread.
        try input.installAudioTap(onBus: 0, bufferSize: frames, format: format) { buffer, _ in
            pipeline.enqueue(buffer)
        }
    }
}

// MARK: - Notifications

extension VoiceMeter {
    /// Nonisolated so the closures aren't main-actor isolated (route changes arrive on a
    /// secondary thread). They only parse the notification and yield a Sendable event.
    private nonisolated static func observeSession(
        posting continuation: AsyncStream<VoiceMeterEvent>.Continuation
    ) -> [any NSObjectProtocol] {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()
        return [
            center.addObserver(forName: AVAudioSession.didBecomeInactiveNotification, object: session, queue: nil) { note in
                if let event = deactivationEvent(from: note.userInfo) { continuation.yield(event) }
            },
            center.addObserver(forName: AVAudioSession.resumptionRecommendationNotification, object: session, queue: nil) { note in
                if let event = resumptionEvent(from: note.userInfo) { continuation.yield(event) }
            },
            center.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: session, queue: nil) { _ in
                continuation.yield(.mediaServicesReset)
            },
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: session, queue: nil) { _ in
                continuation.yield(.otherAudioMayHaveChanged)
            },
            center.addObserver(forName: AVAudioSession.silenceSecondaryAudioHintNotification, object: session, queue: nil) { _ in
                continuation.yield(.otherAudioMayHaveChanged)
            },
        ]
    }

    private nonisolated static func observeEngine(
        _ engine: AVAudioEngine,
        posting continuation: AsyncStream<VoiceMeterEvent>.Continuation
    ) -> any NSObjectProtocol {
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: nil) { _ in
            continuation.yield(.engineStopped)
        }
    }

    /// iOS 27 replaces the interruption notification with "did become inactive" + "resumption
    /// recommendation". Only a system deactivation (call, Siri, alarm) is an interruption; our own
    /// `setActive(false)` on pause also posts this, with source `.app`, and is ignored.
    private nonisolated static func deactivationEvent(from userInfo: [AnyHashable: Any]?) -> VoiceMeterEvent? {
        guard let context = userInfo?[AVAudioSession.deactivationContextKey] as? AVAudioSession.DeactivationContext,
              context.source == .system else { return nil }
        return .interruptionBegan
    }

    private nonisolated static func resumptionEvent(from userInfo: [AnyHashable: Any]?) -> VoiceMeterEvent? {
        guard let context = userInfo?[AVAudioSession.resumptionContextKey] as? AVAudioSession.ResumptionContext else {
            return nil
        }
        return .interruptionEnded(shouldResume: context.recommendation == .shouldResume)
    }
}
