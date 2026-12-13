import Foundation
import Testing
import PrayerTiming

private let start = Date(timeIntervalSinceReferenceDate: 0)

private func at(_ seconds: TimeInterval) -> Date {
    start.addingTimeInterval(seconds)
}

private func voiced(_ from: Double, _ length: Double = 1.5, stream: Int = 1) -> VoiceWindow {
    VoiceWindow(stream: stream, start: from, duration: length, voiced: true)
}

@Suite("Prayer session: the 5-minute rule")
struct PrayerSessionPassTests {
    @Test(arguments: [
        (299.0, false),  // 4:59
        (299.9, false),  // still 4:59 in whole seconds, as the record stores it
        (300.0, true),   // 5:00
        (1_200.0, true),
    ])
    func uninterrupted(listened: TimeInterval, passes: Bool) {
        let session = PrayerSession().listening(at: start)
        #expect(session.hasPassed(at: at(listened)) == passes)
    }

    /// Listens, is interrupted for 10 minutes by a call, then resumes. The call never counts.
    @Test(arguments: [
        (120.0, 179.0, false),  // 4:59
        (120.0, 180.0, true),   // 5:00
    ])
    func acrossAnInterruption(before: TimeInterval, after: TimeInterval, passes: Bool) {
        let resumedAt = before + 600
        let session = PrayerSession()
            .listening(at: start)
            .halted(.interrupted, at: at(before))
            .interruptionEnded(resumed: true, at: at(resumedAt))
        #expect(session.phase == .listening)
        #expect(session.elapsed(at: at(resumedAt + after)) == before + after)
        #expect(session.hasPassed(at: at(resumedAt + after)) == passes)
    }

    @Test func interruptionEndedWithoutResumeWaitsForATap() {
        let waiting = PrayerSession()
            .listening(at: start)
            .halted(.interrupted, at: at(200))
            .interruptionEnded(resumed: false, at: at(260))
        #expect(waiting.phase == .awaitingResume)
        #expect(waiting.elapsed(at: at(900)) == 200)

        let resumed = waiting.listening(at: at(900))
        #expect(resumed.hasPassed(at: at(999)) == false)
        #expect(resumed.hasPassed(at: at(1_000)))
    }

    @Test func interruptionEndedIsIgnoredUnlessInterrupted() {
        let paused = PrayerSession().listening(at: start).halted(.paused, at: at(10))
        #expect(paused.interruptionEnded(resumed: true, at: at(20)) == paused)
    }

    @Test(arguments: [
        (0.0, 300.0),
        (120.0, 180.0),
        (300.0, 0.0),
        (500.0, 0.0),
    ])
    func remaining(listened: TimeInterval, left: TimeInterval) {
        let session = PrayerSession().listening(at: start)
        #expect(session.remaining(at: at(listened)) == left)
    }

    @Test func carriesOnFromStoredSeconds() {
        let session = PrayerSession(elapsedSeconds: 250, voicedSeconds: 40).listening(at: start)
        #expect(session.hasPassed(at: at(49)) == false)
        #expect(session.hasPassed(at: at(50)))
        #expect(session.voicedSeconds == 40)
    }
}

@Suite("Prayer session: pause, resume and other audio")
struct PrayerSessionFlowTests {
    @Test func idleIsNotListening() {
        let session = PrayerSession()
        #expect(session.phase == .idle)
        #expect(!session.micIsLive)
        #expect(!session.isCounting)
        #expect(session.elapsed(at: at(1_000)) == 0)
    }

    @Test func pauseStopsTheClockAndResumeCarriesOn() {
        let paused = PrayerSession().listening(at: start).halted(.paused, at: at(100))
        #expect(paused.phase == .paused)
        #expect(!paused.micIsLive)
        #expect(paused.elapsed(at: at(5_000)) == 100)

        let resumed = paused.listening(at: at(5_000))
        #expect(resumed.elapsed(at: at(5_060)) == 160)
    }

    @Test func listeningTwiceKeepsTheOriginalStart() {
        let session = PrayerSession().listening(at: start)
        #expect(session.listening(at: at(50)) == session)
    }

    @Test func voiceCountsOnlyWhileListening() {
        let paused = PrayerSession().listening(at: start).halted(.paused, at: at(10))
        #expect(paused.recording(voiced(0)).voicedSeconds == 0)

        let listening = PrayerSession().listening(at: start)
        #expect(listening.recording(voiced(0)).voicedSeconds == 1.5)
    }

    @Test func otherAudioStopsVoiceCountingButNotTheClock() {
        let withMusic = PrayerSession().listening(at: start).withOtherAudio(true)
        #expect(withMusic.micIsLive)
        #expect(!withMusic.isCounting)

        let heard = withMusic.recording(voiced(0)).recording(voiced(0.75))
        #expect(heard.voicedSeconds == 0)
        #expect(heard.elapsed(at: at(300)) == 300)
        #expect(heard.hasPassed(at: at(300)))
    }

    @Test func musicStoppingLetsVoiceCountAgainButNotTheMusicTime() {
        let session = PrayerSession()
            .listening(at: start)
            .withOtherAudio(true)
            .recording(voiced(0))       // during music: 0-1.5 claimed, not counted
            .withOtherAudio(false)
            .recording(voiced(0.75))    // overlaps the music window: only 1.5-2.25 counts
            .recording(voiced(1.5))     // 2.25-3.0
        #expect(session.isCounting)
        #expect(session.voicedSeconds == 1.5)
    }
}

@Test func timerWithoutMicrophone() {
    let start = Date.now
    let session = PrayerSession().listening(at: start, microphone: false)
    #expect(!session.micIsLive)
    #expect(!session.isCounting)
    #expect(!session.hasPassed(at: start.addingTimeInterval(299)))
    #expect(session.hasPassed(at: start.addingTimeInterval(300)))
    #expect(session.voicedSeconds == 0)
}
