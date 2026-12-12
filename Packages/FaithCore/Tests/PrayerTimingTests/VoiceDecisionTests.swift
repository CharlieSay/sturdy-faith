import Testing
import PrayerTiming

@Suite("Voice labels")
struct VoiceLabelsTests {
    @Test(arguments: [
        ([LabelScore(label: "speech", confidence: 0.9)], true),
        ([LabelScore(label: "babble", confidence: 0.5)], true),      // threshold is inclusive
        ([LabelScore(label: "speech", confidence: 0.49)], false),
        ([LabelScore(label: "music", confidence: 0.99)], false),     // not a voice label
        ([LabelScore(label: "music", confidence: 0.99), LabelScore(label: "singing", confidence: 0.6)], true),
        ([], false),
    ])
    func isVoiced(scores: [LabelScore], expected: Bool) {
        #expect(VoiceLabels.isVoiced(scores) == expected)
    }

    @Test(arguments: [
        (["dog", "speech"], true),
        (["dog", "music"], false),
        ([], false),
    ])
    func isUsable(known: [String], expected: Bool) {
        #expect(VoiceLabels.isUsable(knownLabels: known) == expected)
    }
}

@Suite("Energy voice detector")
struct EnergyVoiceDetectorTests {
    /// Feeds levels in order from a fresh detector (floor -50 dB) and returns each decision.
    private func decisions(_ levels: [Float]) -> [Bool] {
        var detector = EnergyVoiceDetector()
        return levels.map { level in
            let (next, voiced) = detector.observing(levelDB: level)
            detector = next
            return voiced
        }
    }

    @Test(arguments: [
        ([-30], [true]),                 // 20 dB over the floor
        ([-40], [true]),                 // exactly floor + margin
        ([-45], [false]),                // only 5 dB over
        ([-70, -58], [false, false]),    // floor drops to -70, but -58 is under the absolute minimum
        ([-70, -54], [false, true]),
    ] as [([Float], [Bool])])
    func decides(levels: [Float], expected: [Bool]) {
        #expect(decisions(levels) == expected)
    }

    @Test func floorDropsAtOnceAndRisesSlowly() {
        let quiet = EnergyVoiceDetector().observing(levelDB: -70).detector
        #expect(quiet.noiseFloor == -70)

        var loud = quiet
        for _ in 0..<100 { loud = loud.observing(levelDB: 0).detector }
        #expect(abs(loud.noiseFloor - (-70 + 100 * EnergyVoiceDetector.floorRise)) < 0.01)
    }

    @Test(arguments: [
        ([Float](repeating: 1, count: 8), 1, 0),
        ([Float](repeating: 0.1, count: 8), 1, -20),
        ([Float](repeating: 0, count: 8), 1, -160),
        ([1, 0, 1, 0, 1, 0, 1, 0], 2, 0),      // stride skips the zeros
    ] as [([Float], Int, Float)])
    func levelDB(samples: [Float], stride: Int, expected: Float) {
        let level = samples.withUnsafeBufferPointer { buffer in
            EnergyVoiceDetector.levelDB(samples: buffer.baseAddress!, count: samples.count / stride, stride: stride)
        }
        #expect(abs(level - expected) < 0.01)
    }

    @Test func levelOfNoSamples() {
        let level = [Float(1)].withUnsafeBufferPointer {
            EnergyVoiceDetector.levelDB(samples: $0.baseAddress!, count: 0, stride: 1)
        }
        #expect(level == -160)
    }
}
