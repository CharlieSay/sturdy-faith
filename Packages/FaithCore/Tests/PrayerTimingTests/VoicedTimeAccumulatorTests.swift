import Testing
import PrayerTiming

/// One window arriving at the accumulator, and whether counting was on when it arrived.
struct Arrival: Sendable, CustomTestStringConvertible {
    let window: VoiceWindow
    let counting: Bool

    var testDescription: String {
        "s\(window.stream) \(window.start)+\(window.duration) \(window.voiced ? "V" : "-")\(counting ? "" : " off")"
    }
}

private func win(
    _ start: Double, _ duration: Double = 1.5, voiced: Bool = true, stream: Int = 1, counting: Bool = true
) -> Arrival {
    Arrival(window: VoiceWindow(stream: stream, start: start, duration: duration, voiced: voiced), counting: counting)
}

private func total(_ arrivals: [Arrival], seededWith seed: Double = 0) -> Double {
    arrivals.reduce(VoicedTimeAccumulator(seconds: seed)) { $0.adding($1.window, counting: $1.counting) }.seconds
}

@Suite("Voiced time accumulator")
struct VoicedTimeAccumulatorTests {
    @Test("Overlapping windows count once", arguments: [
        ([win(0)], 1.5),
        ([win(0), win(0.75), win(1.5)], 3.0),          // classifier's 50% overlap
        ([win(0), win(0)], 1.5),                        // the same window twice
        ([win(0), win(0.5, 0.5)], 1.5),                 // a window inside one already counted
        ([win(0), win(3)], 3.0),                        // a gap between voiced windows
        ([win(0), win(0.75, voiced: false), win(1.5)], 3.0),
        ([win(0, voiced: false), win(0.75, voiced: false)], 0.0),
    ])
    func overlaps(arrivals: [Arrival], expected: Double) {
        #expect(total(arrivals) == expected)
    }

    @Test("Time while counting was off can't be counted later", arguments: [
        ([win(0, counting: false), win(0)], 0.0),
        ([win(0, counting: false), win(0.75)], 0.75),
        ([win(0, counting: false), win(0.75), win(1.5)], 1.5),
        ([win(0, voiced: false, counting: false), win(0.75)], 0.75),
    ])
    func countingOff(arrivals: [Arrival], expected: Double) {
        #expect(total(arrivals) == expected)
    }

    @Test("A mic restart starts a new stream at zero", arguments: [
        ([win(10), win(0, stream: 2)], 3.0),
        ([win(0, counting: false), win(0, stream: 2)], 1.5),
    ])
    func newStream(arrivals: [Arrival], expected: Double) {
        #expect(total(arrivals) == expected)
    }

    @Test func emptyWindowsAreIgnored() {
        #expect(total([win(0, 0), win(1, -1)]) == 0)
    }

    @Test(arguments: [(0.0, 1.5), (40.0, 41.5), (-5.0, 1.5)])
    func seededFromStoredSeconds(seed: Double, expected: Double) {
        #expect(total([win(0)], seededWith: seed) == expected)
    }
}
