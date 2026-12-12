import Foundation

/// One analysis window from the Voice Meter: a span of the live input stream and whether a voice
/// was present in it. Times are seconds from the start of `stream`. Holds no audio.
struct VoiceWindow: Sendable, Equatable {
    /// Changes every time the microphone restarts, because stream time starts again at zero.
    let stream: Int
    let start: Double
    let duration: Double
    let voiced: Bool

    var end: Double { start + duration }
}

/// Pure. Adds up voiced seconds from timestamped window decisions.
///
/// Windows overlap (the classifier uses 50% overlap), so the total is the union of voiced spans,
/// never the sum of window lengths. Spans that arrive while counting is off are claimed as
/// "covered" so a later overlapping voiced window can't count them after the fact.
///
/// Candidate for the FaithCore package (with table-driven tests).
struct VoicedTimeAccumulator: Sendable, Equatable {
    private(set) var seconds: Double
    private var stream: Int?
    private var coveredUntil: Double = -.infinity

    init(seconds: Double = 0) {
        self.seconds = max(0, seconds)
    }

    /// Returns a new accumulator with `window` applied.
    /// - Parameter counting: false while paused, interrupted or other audio is playing.
    func adding(_ window: VoiceWindow, counting: Bool) -> VoicedTimeAccumulator {
        var next = self
        if window.stream != stream {
            next.stream = window.stream
            next.coveredUntil = -.infinity
        }
        guard window.duration > 0, window.end > next.coveredUntil else { return next }

        if !counting {
            next.coveredUntil = window.end
        } else if window.voiced {
            next.seconds += window.end - max(window.start, next.coveredUntil)
            next.coveredUntil = window.end
        }
        return next
    }
}
