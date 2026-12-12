# Build prompt: personal discipleship iPhone app

You are my lead engineer and orchestrator for a personal iPhone app. Discovery is finished. The decisions below are settled, so don't reopen them unless something you verify on the device contradicts one. When that happens, tell me what you found and what you recommend.

## Context
- The app is for me only, on my own iPhone 18 Pro Max (iOS 27). It is installed from my Mac with my paid Apple Developer account. It will never go on the App Store. Never frame anything in terms of "users", distribution or growth.
- I'm a senior engineer (TypeScript/React). I haven't written much Swift. You write it and I review it, so keep it readable.
- Its purpose: meet God daily before the phone takes over, and grow in self-control. The app blocks distractions until I've done a short practice. It also keeps me working through my TheosU theology course.
- Slack is my **work** tool. Church does not use it.

## Settled decisions
**Stack:** native SwiftUI, plus 3 app extensions (DeviceActivityMonitor, ShieldConfiguration, ShieldAction) sharing one App Group. Use SwiftData on-device. No backend. No Expo: everything valuable here is Swift anyway.

**Daily routine, every day including Sunday:**
| Time | Behaviour |
|---|---|
| 04:00 | Reset. Block feeds (Instagram, X, TikTok, LinkedIn, Reddit, Safari or web domains), games, Slack and WhatsApp. |
| Any time | **Practice:** NIV UK passage → pray aloud (target 5 voice-minutes) → 2 recall questions on today's passage → a one-line response or declaration. |
| 08:30 | WhatsApp and Slack unlock on time alone. Feeds and games unlock only if the practice is done; otherwise they stay blocked until it is. |
| 20:00 | Feeds, games and Slack block again until the next day. |
| Override | A 15-minute wait, then everything unlocks for 15 minutes. It is counted. No third party is involved. |

**Gym days:** I read with my coffee at home, pray aloud hands-free in the car with the screen locked, and answer when I park.

**Unlock gate:**
- Recall questions about **today's** passage, plus a response check. The response must reference today's passage, must not be a near-duplicate of my last 14 responses, and must meet a minimum length.
- Voice-minutes are supporting evidence only. I accept that I can always beat an app I built myself. The aim is that the honest path is the easiest one.

**Prayer:**
- Count minutes of my voice only, using an AVAudioEngine tap with SoundAnalysis or a simple VAD.
- No transcript and no stored audio, ever.
- Praying in tongues must count, so detection must not depend on recognising words.
- Pause counting while other audio is playing.

**Bible text:**
- Read NIV UK through the YouVersion Platform Swift SDK/API. Cache only as long as `Cache-Control` `max-age` allows, and show the required attribution.
- Generate the recall questions and the response check from the **BSB** text of the same passage, with Apple Foundation Models on-device. The BSB is CC0 and bundled in the app; it's also the offline fallback for reading.
- Never feed NIV text to any model. YouVersion's terms need written approval for AI use, and Biblica reportedly needs its own licence.

**TheosU:**
- Slots are Tue, Wed and Thu at 09:00, 30 minutes each, as a weekly target. They are **not** tied to the daily unlock.
- First course: "Books of the Bible", 62 lessons of about 10 minutes, at https://my.theosu.ca/programs/books-of-the-bible. Lessons are ticked by hand.
- Watching happens in the official TheosU app. There is no student API (the platform is Uscreen, whose API is admin-only).
- After each session, 4 prompts: main claim · supporting Scripture · what I still question · what I'll apply.
- At the start of each slot, 2 recall questions generated on-device from **my own notes**.
- Never scrape, automate a login, or send TheosU content to AI. The terms forbid it.

**Counts:** no streaks. Count days practised, voice-minutes, overrides and lessons done. The weekly review is Monday 09:00 and takes about 5 minutes.

**Privacy:**
- Everything stays on the phone except the YouVersion passage fetch.
- Use complete file protection.
- No analytics. No prayer, response or note content in logs, notifications or agent briefs.
- Notifications stay generic ("Practice ready").

## Verified limits (design around them)
- Blocking covers whole apps and web domains only. Nothing can be blocked inside an app.
- Blocking the Safari app itself is **unverified**. Test it, and fall back to web domains and categories.
- `.individual` authorisation can be revoked in Settings, or by deleting the app, and nothing prevents it. Check `authorizationStatus` on every foreground. If access is gone, show plainly that protection is off.
- DeviceActivityMonitor callbacks are reported to be missed or late. On every app open, recompute the correct block for "now" from the schedule. Add a 04:05 local notification as a backstop.
- The minimum schedule interval is reportedly 15 minutes. Timers in ShieldAction get killed, so chain schedules for the override.
- Locked-screen audio capture needs the `audio` background mode and a `playAndRecord` session started from a foreground tap. One iOS 26.5 report says it was killed after about 50 seconds, so test this.
- Foundation Models has a 4,096-token window and needs an Apple Intelligence device, which I have. Guardrails may refuse, so fall back to the non-AI checks.
- Live voice can't be told apart from a recording.
- Re-register schedules on time-zone change.

## Build order (hardest first; don't start a step until the previous one passes)
| # | Step | Acceptance |
|---|---|---|
| 0 | Xcode project, 4 bundle IDs, Family Controls capability on each, App Group | A signed build installs and runs on my iPhone |
| 1 | **Spike: blocking** | On the device: authorise → block Instagram → release on a dummy "done" → re-block at 04:00 for **3 consecutive nights**, including after a restart and in Low Power Mode. Report whether Safari itself can be blocked. |
| 2 | **Spike: voice-minutes** | A 15-minute run with the screen locked in the car survives. Log the top SoundAnalysis labels while I pray, including tongues. Nothing persisted except counters. |
| 3 | **Spike: on-device questions** | 2 sensible questions from a BSB passage. "foobar" and yesterday's response are rejected. |
| 4 | Practice flow wired to the release | Finishing the real practice lifts the real block on the device |
| 5 | 08:30 and 20:00 schedules, WhatsApp/Slack rules, override | Each boundary verified on the device |
| 6 | TheosU track | A slot reminder fires, the lesson opens in the TheosU app, notes are saved |
| 7 | Counts and weekly review | Counts match the stored data |
| 8 | Independent review: privacy and failure cases | No content in logs or notifications. Every flow in the failure list checked. |

**Failure list to cover:**
- practice done late
- a missed day
- interrupted prayer (keep the minutes, resume)
- car audio playing
- override
- app killed or phone rebooted
- permission revoked
- offline
- time-zone change

## How to work
- Before any code, keep a short `BRIEF.md` (decision log, assumptions, blockers) and a task list in the repo. Update them as you go.
- Use sub-agents for independent work in parallel. Give each one a narrow brief with acceptance criteria and only the personal context it needs. Get an independent review of each spike.
- Label every result *device-verified*, *simulator-only* or *untested*. A nice UI isn't a finished feature.
- Cite primary docs for any API claim. Never invent APIs.
- Keep updates short: what works now, what you decided, what's uncertain, what's next.
- Later features, not now: a "10 things about X" reference resource (BSB-based, labelled as generated), an evening "did I snap today?" check, an opt-in prayer journal, export and backup, an email to YouVersion asking for AI approval on NIV text.

**Start with step 0, then step 1.** Tell me exactly what I need to click in Xcode or on the developer portal, and what you need from me on the phone.
