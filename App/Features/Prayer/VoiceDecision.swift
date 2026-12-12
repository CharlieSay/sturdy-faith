import Foundation

/// A classifier label and its confidence. Labels only, never audio.
struct LabelScore: Sendable, Equatable {
    let label: String
    let confidence: Double
}

/// Pure. Decides "voice present" for one SoundAnalysis window.
///
/// Label strings are from the built-in classifier `SNClassifierIdentifier.version1`. Apple doesn't
/// publish the list; it is only readable at runtime via `SNClassifySoundRequest.knownClassifications`
/// (https://developer.apple.com/documentation/soundanalysis/snclassifysoundrequest/knownclassifications).
/// Read on 2026-12-10 from macOS 27.2.1 (303 labels). Confirm on the iPhone with the DEBUG list.
///
/// The set is deliberately wider than "speech": praying in tongues may be heard as speech, babble,
/// chatter or singing, and it must count the same as English (D11).
enum VoiceLabels {
    static let voice: Set<String> = [
        "speech", "whispering", "shout", "yell", "singing", "humming", "babble", "chatter", "rapping",
    ]

    /// Labels score independently (a synthetic voice scored speech 0.98-1.00 in a Mac test),
    /// so one voice label over this threshold is enough.
    static let threshold = 0.5

    static func isVoiced(_ scores: [LabelScore]) -> Bool {
        scores.contains { voice.contains($0.label) && $0.confidence >= threshold }
    }

    /// Whether this classifier model knows any of our voice labels. If not, use the energy fallback.
    static func isUsable(knownLabels: [String]) -> Bool {
        !voice.isDisjoint(with: knownLabels)
    }
}

/// Pure. Fallback voice-activity detection from input level, used only if the classifier can't run.
///
/// Tracks a noise floor (drops at once to a quieter level, creeps up slowly), and calls a buffer
/// voiced when it is well above that floor. Crude: it can't tell a voice from a loud car, which is
/// why the classifier is preferred. Candidate for the FaithCore package.
struct EnergyVoiceDetector: Sendable, Equatable {
    /// dB above the noise floor that counts as voice.
    static let margin: Float = 10
    /// Quietest level that can ever count as voice (dBFS).
    static let absoluteMinimum: Float = -55
    /// dB the floor rises per buffer while it's louder than the floor (~0.25 dB/s at 5 buffers/s).
    static let floorRise: Float = 0.05

    private(set) var noiseFloor: Float = -50

    func observing(levelDB: Float) -> (detector: EnergyVoiceDetector, voiced: Bool) {
        var next = self
        next.noiseFloor = levelDB < noiseFloor ? levelDB : noiseFloor + Self.floorRise
        let voiced = levelDB >= max(noiseFloor + Self.margin, Self.absoluteMinimum)
        return (next, voiced)
    }

    /// Root-mean-square level in dBFS of a run of float samples. Pure.
    static func levelDB(samples: UnsafePointer<Float>, count: Int, stride: Int) -> Float {
        guard count > 0 else { return -160 }
        var sum: Float = 0
        for index in 0..<count {
            let sample = samples[index * stride]
            sum += sample * sample
        }
        let rms = (sum / Float(count)).squareRoot()
        return 20 * log10(max(rms, 1e-8))
    }
}
