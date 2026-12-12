# Discipleship app — brief

Personal iPhone app, one user (Charlie). Not a platform.

## Problem
Inconsistent Scripture, prayer and study. The phone wins the first and last minutes of the day.
One-month goal: little or no snapping at home.

## Decisions (D#)
| # | Decision | Date |
|---|---|---|
| D1 | Daily minimum = passage + ~5 min prayer + one-line response/declaration. Completing it lifts the block. | 2026-12-10 |
| D2 | Deeper study (TheosU + "what did you learn") runs every few days, not daily. | 2026-12-10 |
| D3 | Override = 10–15 min wait. No third party. Personal only. | 2026-12-10 |
| D4 | Prayer: no guided-stage timer. Voice presence (A) or recording/transcript (B). Must be hard to fake. | 2026-12-10 |
| D5 | Block list: Safari, Instagram, X, TikTok, LinkedIn, WhatsApp, Slack, Reddit, games. | 2026-12-10 |
| D6 | TheosU: first track = "Books of the Bible" (already started). | 2026-12-10 |
| D7 | Morning: feeds + games + Slack blocked until 08:30 AND practice done (whichever is later). | 2026-12-10 |
| D8 | Evening: feeds, games and Slack re-block at 20:00. Slack is work only. | 2026-12-10 |
| D9 | Gym days: read at the counter with coffee, pray aloud hands-free in the car, write the response on arrival. | 2026-12-10 |
| D10 | Unlock gate = recall questions on today's passage + a response check. Voice minutes are supporting evidence. Accepted that a self-built app can always be beaten. | 2026-12-10 |
| D11 | Prayer: measure voice minutes only. No transcript, no stored audio. Tongues count. | 2026-12-10 |
| D12 | Reading translation: NIV (UK). Questions and checks generated from the BSB of the same passage. | 2026-12-10 |
| D13 | TheosU slots: Tue/Wed/Thu (nursery days). Weekly target, not tied to the unlock. | 2026-12-10 |
| D14 | Sundays: same minimum, sermon prep doesn't count. | 2026-12-10 |
| D15 | Device: iPhone 18 Pro Max (Apple Intelligence OK), Mac available. Paid dev account to buy. | 2026-12-10 |
| D16 | WhatsApp blocked before 08:30 only. | 2026-12-10 |
| D17 | TheosU slots 09:00 Tue/Wed/Thu. | 2026-12-10 |
| D18 | No streaks. Keep counts. | 2026-12-10 |
| D19 | Stack: native SwiftUI + 3 extensions, no backend (independent review agreed). | 2026-12-10 |

## Assumptions (A#) — not yet confirmed
- A1 The coffee is the anchor for the practice: 5am on gym days, ~8am otherwise.
- A2 WhatsApp and Slack unlock at 08:30 on time alone; feeds also need the practice done.
- A4 Override unlock lasts 15 min. Weekly review Mon 09:00.
- A3 Prayer audio is never stored by default.

## Open questions
- NIV UK specifically on YouVersion (needs an App Key to list versions).
- Email YouVersion/Biblica re on-device AI on NIV text (optional; BSB path avoids it).

## Feasibility (from research/, 2026-12-10)
Status key: V = verified in primary docs · F = forum/secondary only · ? = unknown · T = needs a real-device test

| Capability | Status | Caveat |
|---|---|---|
| Block apps + web domains until practice done (FamilyControls `.individual`) | V | Whole apps only. No "Reels but not DMs". |
| Lift block from in-app completion | V | Main app clears the shared ManagedSettings store |
| Re-block at ~4am daily (DeviceActivity schedule) | V / T | Callbacks reported unreliable (F). Rebuild state on every app open + 4:05 notification |
| Block Safari app itself | ? / T | Domains/categories are documented. The whole app is not. |
| 15-min wait override | F / T | Two chained schedules. Extension timers get killed (F) |
| Stop deletion / revocation | No | Can only notice on next open via `authorizationStatus` |
| Free Apple dev account | No (F) | Paid account needed. 4 bundle IDs (app + 3 extensions) |
| Voice-present minutes, nothing stored, tongues OK | V / T | AVAudioEngine + SoundAnalysis. Label for glossolalia unknown |
| Locked-screen capture for 5–15 min (car) | V / T | One iOS 26.5 report of a kill at ~50s |
| Tell live voice from a sermon on the speakers | No | No public diarisation API. Pause if other audio is playing |
| Recall questions via on-device LLM | V | iPhone 15 Pro+. 4,096-token window. Guardrails may refuse |
| Response check (passage word + not similar to last N) | V | NaturalLanguage embeddings, on-device |
| AI on ESV text | No | Crossway forbids AI processing |
| AI on NIV/NLT/NKJV | ? | YouVersion requires written approval for AI use |
| AI + full offline on BSB / WEB | V | Public domain / CC0 |
| TheosU student API / progress export | No | Uscreen API is admin-only. Terms ban scraping and AI use of content |
| TheosU course deep link | V | `my.theosu.ca/programs/books-of-the-bible` (62 lessons, ~10h). Lesson URLs unknown |

## Proposed stack (independent review agreed; awaiting OK)
Native SwiftUI + 3 extensions (DeviceActivityMonitor, ShieldConfiguration, ShieldAction), SwiftData on-device, no backend.
Reading text via its licensed route. Questions and checks generated from the BSB of the same passage, which is bundled.

## Research
- research/ios-enforcement.md
- research/practice-verification.md
- research/bible-content.md
- research/theosu.md

## Next step
Round 2 answers → lock the stack → spike: authorise, shield, release, re-shield on a real iPhone.
