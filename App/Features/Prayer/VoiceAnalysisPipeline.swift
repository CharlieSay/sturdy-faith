import AVFAudio
import CoreMedia
import PrayerTiming
import SoundAnalysis

/// Turns live microphone buffers into `VoiceWindow` decisions, off the main actor.
///
/// Privacy: each buffer is copied, analysed in memory and dropped. Nothing is written, stored,
/// sent or transcribed. Only window times and a voiced flag leave this type (plus, in DEBUG
/// builds, classifier labels for the on-screen list).
///
/// Concurrency: every mutable property is read and written only on `queue` (SoundAnalysis asks
/// for `analyze` calls to be serialised on a dedicated queue and kept off the real-time thread).
/// That confinement is what makes the `@unchecked Sendable` sound.
final class VoiceAnalysisPipeline: @unchecked Sendable {
    /// Classifier window. 1.5 s with 50% overlap gives a decision every 0.75 s.
    /// Allowed range for `.version1` read at runtime: 0.5-15 s.
    static let windowSeconds = 1.5
    static let overlap = 0.5

    private let queue = DispatchQueue(label: "faith.prayer.voice-analysis", qos: .userInitiated)
    private let stream: Int
    private let sampleRate: Double
    private let continuation: AsyncStream<VoiceMeterEvent>.Continuation

    private var analyzer: SNAudioStreamAnalyzer?
    private var observer: ClassifierObserver?
    private var energy = EnergyVoiceDetector()
    private var framePosition: AVAudioFramePosition = 0
    private var stopped = false

    init(format: AVAudioFormat, stream: Int, continuation: AsyncStream<VoiceMeterEvent>.Continuation) {
        self.stream = stream
        self.sampleRate = format.sampleRate
        self.continuation = continuation
        // Runs before the tap is installed, so nothing can be on `queue` yet.
        setUpClassifier(format: format)
    }

    /// Called from the audio tap. Hands the buffer to the analysis queue and returns at once.
    func enqueue(_ buffer: AVReadOnlyAudioPCMBuffer) {
        queue.async { self.process(buffer) }
    }

    func stop() {
        queue.async {
            self.stopped = true
            self.analyzer?.removeAllRequests()
            self.analyzer = nil
            self.observer = nil
        }
    }

    // MARK: - Queue-confined

    private func setUpClassifier(format: AVAudioFormat) {
        do {
            let request = try SNClassifySoundRequest(classifierIdentifier: .version1)
            guard VoiceLabels.isUsable(knownLabels: request.knownClassifications) else {
                return report(.energyFallback)
            }
            request.windowDuration = CMTime(seconds: Self.windowSeconds, preferredTimescale: 1_000)
            request.overlapFactor = Self.overlap
            let analyzer = SNAudioStreamAnalyzer(format: format)
            let observer = ClassifierObserver(stream: stream, continuation: continuation) { [weak self] in
                self?.classifierFailed()
            }
            try analyzer.add(request, withObserver: observer)
            self.analyzer = analyzer
            self.observer = observer
            report(.classifier)
        } catch {
            report(.energyFallback)
        }
    }

    private func process(_ buffer: AVReadOnlyAudioPCMBuffer) {
        guard !stopped else { return }
        let pcm = AVAudioPCMBuffer(copying: buffer)
        let position = framePosition
        framePosition += AVAudioFramePosition(pcm.frameLength)

        if let analyzer {
            analyzer.analyze(pcm, atAudioFramePosition: position)
        } else {
            emitEnergyWindow(for: pcm, at: position)
        }
    }

    private func emitEnergyWindow(for pcm: AVAudioPCMBuffer, at position: AVAudioFramePosition) {
        guard let channels = pcm.floatChannelData, pcm.frameLength > 0, sampleRate > 0 else { return }
        let level = EnergyVoiceDetector.levelDB(
            samples: channels[0], count: Int(pcm.frameLength), stride: pcm.stride
        )
        let (next, voiced) = energy.observing(levelDB: level)
        energy = next
        let window = VoiceWindow(
            stream: stream,
            start: Double(position) / sampleRate,
            duration: Double(pcm.frameLength) / sampleRate,
            voiced: voiced
        )
        continuation.yield(.window(window))
        #if DEBUG
        let score = LabelScore(label: String(format: "level %.0f dB", level), confidence: 1)
        continuation.yield(.debug(ClassifierSnapshot(top: [score], voiced: voiced, detector: .energyFallback)))
        #endif
    }

    /// The classifier reported an error. Switch to the energy fallback for the rest of this run.
    private func classifierFailed() {
        queue.async {
            self.analyzer?.removeAllRequests()
            self.analyzer = nil
            self.observer = nil
            self.report(.energyFallback)
        }
    }

    private func report(_ detector: VoiceDetector) {
        continuation.yield(.detector(detector))
    }
}

/// Receives SoundAnalysis results and turns each into a `VoiceWindow`. Holds only immutable,
/// Sendable state, so it is safe on whatever thread SoundAnalysis calls it from.
private final class ClassifierObserver: NSObject, SNResultsObserving, Sendable {
    private let stream: Int
    private let continuation: AsyncStream<VoiceMeterEvent>.Continuation
    private let onFailure: @Sendable () -> Void

    init(
        stream: Int,
        continuation: AsyncStream<VoiceMeterEvent>.Continuation,
        onFailure: @escaping @Sendable () -> Void
    ) {
        self.stream = stream
        self.continuation = continuation
        self.onFailure = onFailure
    }

    func request(_ request: any SNRequest, didProduce result: any SNResult) {
        guard let result = result as? SNClassificationResult else { return }
        let scores = VoiceLabels.voice.compactMap { label in
            result.classification(forIdentifier: label).map { LabelScore(label: label, confidence: $0.confidence) }
        }
        let voiced = VoiceLabels.isVoiced(scores)
        let window = VoiceWindow(
            stream: stream,
            start: result.timeRange.start.seconds,
            duration: result.timeRange.duration.seconds,
            voiced: voiced
        )
        continuation.yield(.window(window))
        #if DEBUG
        let top = result.classifications.prefix(3).map { LabelScore(label: $0.identifier, confidence: $0.confidence) }
        continuation.yield(.debug(ClassifierSnapshot(top: Array(top), voiced: voiced, detector: .classifier)))
        #endif
    }

    func request(_ request: any SNRequest, didFailWithError error: any Error) {
        onFailure()
    }

    func requestDidComplete(_ request: any SNRequest) {}
}
