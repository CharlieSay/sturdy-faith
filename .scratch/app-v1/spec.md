Status: ready-for-agent

# Spec: charlies-faith v1

Sources: `BRIEF.md` (decision log D1–D19), `PLAN.md`, `research/` (cited feasibility). Where this spec and those files disagree, this spec wins.

## Problem Statement

My phone gets the first and last hours of my day before God does. I mean to read Scripture and pray every morning, but I'm tired from night wake-ups and reach for the phone instead. Then I'm irritable with my family. I've paid for TheosU and barely used it, because nothing in my week holds a place for it. Willpower and reminders haven't worked. Every habit app I've used could be beaten by tapping "done" or repeating yesterday's answer from memory.

## Solution

An iPhone app, only for me, that holds my distracting apps until I've met with God, then gets out of the way.

- Every morning, feeds and games stay blocked until I've done a short practice: read a passage (NIV UK), pray aloud, answer two questions on today's passage, and write a one-line response.
- The questions change daily and the response must engage with today's passage. That makes faking it deliberate effort, not a lazy tap.
- At 20:00 the feeds and Slack are blocked again. WhatsApp and Slack are only held until 08:30.
- If I really need something, a 15-minute wait unlocks everything for 15 minutes, and it's counted.
- Three mornings a week the app gives TheosU a fixed slot: it opens the next lesson and asks me four questions afterwards.
- It keeps honest counts, never streaks. Everything stays on my phone.

## User Stories

### Blocking and schedule
1. As Charlie, I want to grant Screen Time access to the app once with Face ID, so that it can block apps on my own phone without involving a parent account.
2. As Charlie, I want to choose my feed apps and sites (Instagram, X, TikTok, LinkedIn, Reddit, Safari or web domains) with Apple's picker, so that the block covers exactly what distracts me.
3. As Charlie, I want to choose my games as a separate group, so that they follow the same rules as feeds.
4. As Charlie, I want Slack and WhatsApp as their own groups, so that they can follow different time rules from the feeds.
5. As Charlie, I want everything in my groups blocked from 04:00, so that the day starts without the phone.
6. As Charlie, I want feeds and games to stay blocked until both 08:30 has passed and my practice is done, so that finishing early at the gym doesn't open the feeds at 05:30.
7. As Charlie, I want WhatsApp and Slack to unlock at 08:30 whether or not I've done the practice, so that work and family are never held hostage.
8. As Charlie, I want feeds and games to stay blocked all day if I never do the practice, so that skipping it has a real cost.
9. As Charlie, I want feeds, games and Slack blocked again at 20:00 until the next day, so that evenings belong to my family and my sleep.
10. As Charlie, I want a practice done after 20:00 not to unlock the feeds, so that the evening rule holds.
11. As Charlie, I want the blocked-app screen to say calmly why it's blocked and when it lifts, so that I'm not just met with a wall.
12. As Charlie, I want the blocked-app screen to offer a way into the practice, so that the shortest route past the block is the practice itself.
13. As Charlie, I want calls, texts, Maps and everything not in my groups to stay usable, so that essential access never breaks.
14. As Charlie, I want the block to come back after a restart, a missed background callback or the app being killed, so that the rules hold without my help.
15. As Charlie, I want the app to recompute the correct block every time I open it, so that a missed 04:00 callback corrects itself.
16. As Charlie, I want a generic 04:05 notification, so that I'm prompted to open the app if the reset didn't fire.
17. As Charlie, I want the schedule to follow local time after a time-zone change, so that travel doesn't break it.
18. As Charlie, I want the app to tell me plainly when Screen Time access has been revoked, so that I know protection is off and can re-authorise.
19. As Charlie, I want to change my app groups later, so that I can adjust what's blocked as I learn.

### Override
20. As Charlie, I want to request an override that starts after a 15-minute wait, so that impulse can't open the feeds instantly.
21. As Charlie, I want the override to unlock everything for 15 minutes and then re-block automatically, so that it can't quietly become the rest of the day.
22. As Charlie, I want to cancel a pending override, so that I can change my mind during the wait.
23. As Charlie, I want each override counted, so that my weekly review shows how often I used it.
24. As Charlie, I want the override to work without the app staying open, so that I can lock the phone and wait.

### Daily practice
25. As Charlie, I want today's passage shown in NIV UK, so that I read in the translation I preach from.
26. As Charlie, I want the passage to follow the Bible book I'm studying in TheosU, chapter by chapter, so that my reading and my study support each other.
27. As Charlie, I want the BSB shown if the NIV can't be fetched, so that a lack of signal at 05:00 doesn't stop the practice.
28. As Charlie, I want a prayer step where I pray aloud and the app counts minutes of my voice, so that "I prayed" means I actually spent time praying.
29. As Charlie, I want my praying in tongues counted the same as English, so that the app fits how I actually pray.
30. As Charlie, I want no audio recorded and no transcript made, so that my prayers stay between me and God.
31. As Charlie, I want the prayer step to keep counting with the screen locked in the car, so that I can pray hands-free on the way to the gym.
32. As Charlie, I want counting to pause while other audio is playing, so that a sermon or music on the car speakers doesn't count as my prayer.
33. As Charlie, I want a visible indicator while the microphone is listening, so that recording is never hidden from me.
34. As Charlie, I want the prayer step to last at least 5 minutes, with my voice-minutes recorded, so that the minimum is real and I can see how much of it I spent praying aloud.
35. As Charlie, I want an interrupted prayer (a call, my child) to keep the minutes so far and resume, so that interruptions don't wipe the practice.
36. As Charlie, I want two multiple-choice questions on today's passage, so that I can't pass from memory or without reading.
37. As Charlie, I want the questions to be new every day, so that repeating yesterday's answer doesn't work.
38. As Charlie, I want questions available even when the on-device model refuses or is unavailable, so that the gate never locks me out because of an AI hiccup.
39. As Charlie, I want to retry a question I get wrong after rereading, so that the gate teaches rather than punishes.
40. As Charlie, I want my one-line response rejected if it's too short, doesn't refer to today's passage, or is close to anything from the last 14 days, so that "foobar" and copy-paste don't count.
41. As Charlie, I want to be told why a response was rejected, so that I can write a real one.
42. As Charlie, I want the practice marked complete once all four steps pass, so that the block lifts according to the rules.
43. As Charlie, I want to be able to finish the steps at different times and places (read at home, pray in the car, answer on arrival), so that the practice fits gym days.
44. As Charlie, I want the practice day to run from 04:00 to 04:00, so that a late-night practice doesn't land on the wrong day.

### TheosU study
45. As Charlie, I want my current course ("Books of the Bible", 62 lessons) set up with its course link, so that my next session is one tap away.
46. As Charlie, I want the next lesson shown with a button that opens the TheosU app or site, so that I never have to work out where I was.
47. As Charlie, I want reminders at 09:00 on Tuesday, Wednesday and Thursday, so that study has a fixed place in my week.
48. As Charlie, I want a 30-minute study timer, so that the session has a clear end.
49. As Charlie, I want to tick lessons done by hand, so that my progress record is honest about being self-reported.
50. As Charlie, I want four prompts after each session (main claim, supporting Scripture, what I still question, what I'll apply), so that I retain something rather than just watching.
51. As Charlie, I want two recall questions from my own past notes at the start of each slot, so that earlier lessons stick.
52. As Charlie, I want TheosU kept separate from the daily unlock, so that study never replaces Bible reading and prayer.
53. As Charlie, I want TheosU to stay reachable during my study slot, so that the block never gets in the way of planned study.

### Counts and review
54. As Charlie, I want to see days practised this month, so that I have an honest count without streak pressure.
55. As Charlie, I want a missed day to show as a miss and nothing more, so that I start fresh the next morning without shame.
56. As Charlie, I want weekly counts of voice-minutes, overrides and lessons done, so that I can see patterns.
57. As Charlie, I want a 5-minute review prompt on Monday at 09:00, so that I look at the week on purpose.
58. As Charlie, I want no score, level or badge for holiness, so that the app never pretends to measure my standing with God.

### Privacy and trust
59. As Charlie, I want all prayer, response and note content kept on my phone, so that nothing personal leaves the device.
60. As Charlie, I want notifications that never show content ("Practice ready"), so that my lock screen reveals nothing.
61. As Charlie, I want no analytics and no content in logs, so that there is no trail of my private life.
62. As Charlie, I want generated questions labelled as generated and based on the BSB, so that I never mistake AI output for Scripture or authority.
63. As Charlie, I want the NIV shown with the required attribution and cached only as long as allowed, so that the app respects the licence.

## Implementation Decisions

**Platform.** Native SwiftUI app plus three Screen Time extensions (DeviceActivityMonitor, ShieldConfiguration, ShieldAction) sharing one App Group. iOS 27 on iPhone 18 Pro Max. Installed with Charlie's paid developer team, which needs the Family Controls capability on all four bundle IDs. Authorisation is FamilyControls `.individual`. No backend. No Expo.

**Practice day.** A practice day runs from 04:00 local to 04:00 local the next day. Every date-based decision uses the practice day, not the calendar day.

**Module: Day Policy (pure, deep).** One function-shaped interface. It maps inputs to a block plan:
- *Inputs:* the current instant; the time zone; the schedule configuration (reset 04:00, morning release 08:30, evening block 20:00); whether and when the current practice day's practice was completed; any override requests (requested-at, cancelled); the Screen Time authorisation status.
- *Output:* for each group (feeds+games, Slack, WhatsApp), whether it is blocked now and why (reset, awaiting practice, before 08:30, evening, override active); the next boundary instant; and whether protection is off because authorisation is missing.
- *Rules:*
  - Feeds and games are unblocked only if the time is between 08:30 and 20:00 **and** the practice is complete.
  - Slack is unblocked between 08:30 and 20:00.
  - WhatsApp is unblocked from 08:30 to the next reset.
  - An override unblocks every group from requested-at + 15 min until requested-at + 30 min.
  - A cancelled override has no effect.

  The Day Policy owns every rule. Adapters never decide anything.

**Module: Practice Gate (pure, deep).** Maps inputs to a verdict:
- *Inputs:* today's passage (reference, BSB text, NIV text if available); the question set with answer keys; the answers given; the prayer step's elapsed time; the response text; the last 14 practice days' responses.
- *Output:* complete or not, plus a reason for each failed step.
- *Rules:*
  - Prayer passes when elapsed time is at least 5 minutes. Voice-minutes are recorded as evidence and are not a gate (D10).
  - Questions pass when every answer is correct. Retries are allowed.
  - The response passes when it meets a minimum length, refers to today's passage, and is not near-duplicate of the recent responses.
  - "Refers to the passage" means it contains a distinctive content word from either translation's text (plain tokenisation, no ML on NIV text) or names the reference.
  - Near-duplicate means above a threshold on either edit similarity or NaturalLanguage sentence-embedding similarity. These are computed on Charlie's own responses only.

**Module: Question Source.**
- Produces two multiple-choice questions with answer keys from the BSB text of today's passage.
- First choice: Apple Foundation Models with structured generation.
- Fallback when the model is unavailable, refuses or returns bad output: deterministic cloze questions. Blank a distinctive word from a BSB verse, with distractors drawn from the passage.
- NIV text is never given to any model.
- Questions are generated once per practice day and stored.

**Module: Passage Source.**
- The reading plan walks the current TheosU book, one chapter per practice day.
- NIV UK is fetched through the YouVersion Platform. Respect `Cache-Control` `max-age` and show attribution.
- The full BSB is bundled as the offline fallback and as the question source.
- Whether the YouVersion App Key is designed for client use needs checking before it ships in the binary. If it isn't, flag it. Don't build a backend without asking.

**Module: Voice Meter (adapter).**
- AVAudioEngine tap feeding SoundAnalysis speech classification, or a simple VAD.
- Uses the `audio` background mode with a `playAndRecord` session, started from a foreground tap.
- Emits voiced seconds only. Audio buffers are never written anywhere.
- Pauses counting while other audio is playing.

**Module: Enforcement (adapter).**
- Translates a block plan into named ManagedSettings stores, one per group.
- Registers DeviceActivity schedules for the next boundaries: 04:00, 08:30, 20:00, and the override start and end.
- The monitor extension and the app both call the Day Policy with the shared state and apply the result. Nothing in the extensions makes its own decision.
- Checks authorisation status on every foreground.
- Re-registers schedules when the time zone changes.
- The ShieldConfiguration extension shows a calm explanation and the release time.
- The ShieldAction extension opens the app to the practice. Whether it can start an override itself is untested; the default is to request the override in the app.

**Module: Study.** Course, lessons (numbered 1–62, ticked by hand), sessions (timestamp, duration, the 4 prompt answers), slot reminders (Tue/Wed/Thu 09:00), and recall questions from Charlie's own notes (Foundation Models, with a fallback that re-asks a past "main claim"). It only opens links: no login, scraping or TheosU content in any model.

**Module: Counts.** Derived on read from the stored data: days practised per month, voice-minutes per week, overrides per week, lessons per week. No streak concept is stored or shown. The Monday 09:00 review reminder is generic.

**Storage.**
- SwiftData in the App Group container.
- Shared enforcement state (practice-day completion, override requests, app-group tokens) uses `completeUntilFirstUserAuthentication` protection, because extensions must read it while the phone is locked at 04:00.
- Responses, notes and prayer evidence use `complete` protection.
- Notifications are generic.
- No analytics SDK. Logging never includes content.

## Testing Decisions

**What a good test is here.** It exercises external behaviour through a seam with plain values and asserts on the output. It never mocks Apple frameworks or inspects internals. Tests are table-driven with Swift Testing.

**Seam 1: Day Policy.** Almost all the risk lives here. Cover at least:
- each boundary: 03:59 / 04:00, 08:29 / 08:30, 19:59 / 20:00
- practice done at 05:30, at 10:00, at 19:30 and at 21:00
- a missed day
- override pending, active and expired; a cancelled override; an override across 20:00
- Sunday
- a time-zone change mid-day
- daylight-saving changes in the UK (March and October)
- authorisation revoked

**Seam 2: Practice Gate.** Cover:
- "foobar"
- empty and too-short responses
- an exact repeat of yesterday's response; a lightly edited repeat from 10 days ago; a repeat from 15 days ago (allowed)
- a response naming only the reference
- a response using an NIV-only word
- wrong then right answers
- prayer elapsed time of 4:59 and 5:00

**Adapters are not unit-tested.** Enforcement, Voice Meter, Question Source (the model path) and Passage Source (the network path) are verified on the device against checklists. Each result is recorded as *device-verified*, *simulator-only* or *untested*. Required device checks:
1. Authorise → block → release on completion → re-block at 04:00, three nights in a row, including after a restart and in Low Power Mode.
2. Whether the Safari app itself can be blocked.
3. A 15-minute locked-screen voice run in the car, logging the SoundAnalysis labels while praying in tongues.
4. Foundation Models question quality and the fallback path.
5. Override start and end with the app closed.

**Prior art:** none. This is a new repo, and these two seams set the pattern.

## Out of Scope
- An App Store, TestFlight or any other user. Android, web, iCloud sync, any backend.
- An accountability partner or anyone else receiving data.
- Prayer recording, transcripts, a prayer journal.
- AI explanations, a "10 things about X" reference resource, chat about Scripture.
- Any AI use of NIV text (pending YouVersion approval, not requested yet).
- TheosU progress sync, scraping, an automated login, video embedding.
- An evening "did I snap today?" check.
- Export and backup.
- Blocking inside an app (e.g. Reels but not DMs). iOS doesn't support it.

## Further Notes
- **Build order (hardest first):** project and signing → blocking test build (device check 1–2) → voice test build (3) → questions test build (4) → practice wired to release → schedules and override → study → counts → independent privacy and failure review. Don't start a step until the previous one passes.
- **Unknowns to resolve on the device:**
  - Safari as a whole app.
  - The SoundAnalysis label for tongues.
  - A reported ~50-second background audio kill (iOS 26.5).
  - DeviceActivity callback reliability.
  - The 15-minute minimum schedule interval, which bears on the override.
  - Whether ShieldAction can start a schedule.
  - The NIV UK version ID on YouVersion, which needs an App Key.
- Bypass is always possible: revoke access or delete the app. The design makes the honest path easiest and surfaces when protection is off. It doesn't claim to be unbeatable.
- The app never claims to measure spiritual growth or sincerity. Counts are evidence of practice only.
