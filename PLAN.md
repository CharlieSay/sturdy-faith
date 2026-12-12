# Discipleship app: plan v1

One user, one iPhone (18 Pro Max). Installed from Charlie's Mac with a paid developer account. No backend.
Decisions and feasibility evidence: [BRIEF.md](BRIEF.md). Sources: [research/](research/).

## 1. Problem
The phone takes the first and last hours of the day. Scripture, prayer and TheosU slip. Tiredness feeds irritability at home.
Goal after a month: Charlie snaps at home rarely or never, and meets God daily before the feeds.

## 2. Routines

### Daily (every day, including Sunday)
| Time | What happens |
|---|---|
| 04:00 | Reset. Feeds, games, Slack and WhatsApp are blocked. |
| With coffee | **Practice:** NIV UK passage → pray aloud (target 5 voice-minutes) → 2 questions on today's passage → one-line response or declaration. |
| Gym days | Read at the counter. Start the prayer before pulling away and pray hands-free while driving. Answer and write on arrival. |
| 08:30 | WhatsApp and Slack unlock *(on time alone, so work and family are never held hostage)*. Feeds and games unlock only if the practice is done. Otherwise they stay blocked until it is. |
| 20:00 | Feeds, games and Slack block again until the next day. |
| Any time | **Override:** wait 15 min, then everything unlocks for 15 min. The count goes in the weekly review. |

### Weekly
| When | What |
|---|---|
| Tue / Wed / Thu 09:00 | TheosU, 30 min. The app shows the next lesson and opens it in the TheosU app. Afterwards, 4 prompts: main claim · supporting Scripture · what I still question · what I'll apply. |
| Start of each TheosU slot | 2 recall questions generated from **my own notes** from earlier sessions. |
| Mon 09:00 | Weekly review, about 5 min. Counts only: days practised, voice-minutes, overrides, lessons done. No streaks. |

Defaults Charlie hasn't explicitly confirmed are marked *(default)*: WhatsApp/Slack unlocking at 08:30 on time alone, the 15-min unlock length and the Monday review.

## 3. First version, in priority order
1. **Enforcement:** authorise; choose apps with Apple's picker; the 04:00, 08:30 and 20:00 schedules; release when the practice is done; the 15-min override; rebuild the block state on every app open; detect revoked permission.
2. **Practice:** passage from YouVersion (NIV UK), with the bundled BSB as an offline fallback; voice-minute counter (no audio stored, tongues count); questions generated on-device from the BSB text of the same passage; response check (must reference today's passage, must not be near-duplicate of the last 14 responses, minimum length).
3. **Reading plan:** follows the TheosU book Charlie is on, chapter by chapter.
4. **TheosU track:** course link, a lesson list ticked by hand (62 lessons), slot reminders, notes with the 4 prompts, recall from his own notes.
5. **Counts and weekly review.**

**Later:** a "10 things about X" reference resource (generated from the BSB on-device, labelled as an explanation); an evening "did I snap today?" check; an opt-in prayer journal; export and backup; an email to YouVersion asking for AI approval on NIV text.

## 4. Architecture
- **Xcode project:** a SwiftUI app plus 3 extensions (DeviceActivityMonitor, ShieldConfiguration, ShieldAction) sharing one App Group.
- **Modules:**
  - `Enforcement` — ManagedSettings stores and schedules
  - `Practice` — reading, prayer audio counter, checks
  - `Study` — TheosU
  - `Review`
- **Storage:** SwiftData in the App Group container with complete file protection. Extensions read a small shared state: today's completion and the override expiry.
- **Network:** only the YouVersion passage fetch (reference + App Key). Whether the App Key is meant to be public is still to check. Nothing else leaves the phone.
- **Why native, not Expo:** every valuable piece (blocking, background audio, on-device model) is Swift anyway. Expo adds a bridge and a pre-1.0 dependency on the critical path.

## 5. Flows and failure cases
| Situation | Behaviour |
|---|---|
| Normal day | Practice done → feeds unlock at 08:30 or at completion, whichever is later. |
| Practice done late (e.g. 19:00) | Feeds open 19:00–20:00 only. |
| Missed day | Feeds stay blocked all day. The next day starts fresh. The miss shows in the monthly count. No shaming. |
| Interrupted prayer (call, child) | Voice-minutes so far are kept. Resume from where you stopped. |
| Car audio playing | Counting pauses while other audio is playing. |
| Override | 15-min wait screen → 15-min unlock → block returns. Counted. |
| App killed, phone rebooted, 04:00 callback missed | On next open the app recomputes the correct block for "now" from the schedule. A 04:05 notification prompts an open. |
| Screen Time permission revoked or app deleted | Can't be prevented. On next open the app shows that it's not protecting you and asks you to re-authorise. |
| Offline | BSB fallback for the passage. Questions and checks work offline. |
| Time-zone change | The schedule uses local wall-clock time and is re-registered on the time-zone-change notification. |

## 6. Privacy and content
- **Stays on the phone, always:** prayer audio (never written to disk, counters only), responses, notes and counts. No analytics, no content in logs, notifications generic ("Practice ready").
- **AI:** Apple's on-device model only, fed BSB text and Charlie's own notes. Never NIV text or TheosU material.
- **TheosU:** links and Charlie's own notes only. No scraping, no transcripts, no automated login.
- **YouVersion:** cache only as long as the `Cache-Control` header allows. Show the required attribution.

## 7. Build sequence
| # | Step | Done when |
|---|---|---|
| 0 | Paid developer account. Family Controls capability on the 4 bundle IDs. | Signed build installs on the iPhone |
| 1 | **Spike: blocking** | On the device: authorise → block Instagram → release on a dummy "done" → re-block at 04:00 for **3 nights**, including after a restart and in Low Power Mode. Test whether Safari can be blocked. |
| 2 | **Spike: voice minutes** | A 15-min run with the screen locked in the car survives. Labels logged while praying, including tongues. Nothing stored except counters. |
| 3 | **Spike: on-device questions** | 2 sensible questions from a BSB passage. "foobar" and yesterday's response are rejected. |
| 4 | Practice flow wired to the release | Finishing the real practice lifts the real block on the device |
| 5 | 08:30 and 20:00 schedules, WhatsApp/Slack rules, override | Each schedule boundary verified on the device |
| 6 | TheosU track | A slot reminder fires; the lesson opens in the TheosU app; notes saved |
| 7 | Counts and weekly review | Counts match the data |
| 8 | Independent review: privacy and failure cases | No sensitive content in logs or notifications; every case in §5 checked |

Every result is labelled *device-verified*, *simulator-only* or *untested*.
