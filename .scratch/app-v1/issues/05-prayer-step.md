# 05: Prayer step with voice-minute counting

**What to build:** A prayer step where Charlie taps start, prays aloud, and the app counts the seconds he is actually speaking. A clear microphone indicator is on the whole time. The step lasts at least 5 minutes and records voice-minutes as evidence. Nothing is recorded or transcribed. Counting pauses while other audio plays and resumes after an interruption.

**Blocked by:** 01: App skeleton that runs in the simulator, with tests

**Status:** ready-for-agent

- [ ] A visible indicator shows whenever the microphone is listening (simulator).
- [ ] A 5-minute minimum timer runs, and the step reports complete at 5:00 and not at 4:59 (simulator).
- [ ] Voiced seconds are counted from the microphone and stored as voice-minutes. In the simulator this uses the Mac microphone.
- [ ] No audio buffer or transcript is written anywhere, and nothing about the audio is logged beyond counts.
- [ ] Counting pauses while other audio is playing (simulator for the pause logic; device for real car audio).
- [ ] An interruption such as a call keeps the minutes so far and the step can resume (simulator for the logic; device for a real call).
- [ ] Prayer evidence is stored with the stronger data protection class.
- [ ] Device-only check, later: a 15-minute locked-screen run in the car with the screen locked, logging the SoundAnalysis labels seen while praying in tongues. Record the result as device-verified, simulator-only or untested.
