<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark.svg">
  <img alt="Sturdy Faith: read, pray, questions, respond" src="docs/images/banner-light.svg" width="100%">
</picture>

A personal iPhone app for one daily discipleship practice: read a chapter, pray aloud, answer two questions on what you read, and write a response in your own words. It's built for one person and installed from a Mac. It won't go on the App Store.

The next stage uses Screen Time to keep feeds, games and work chat locked each morning until the practice is done, and again from 20:00.

<table>
  <tr>
    <td><img src="docs/images/today.png" alt="Today: the day's passage, opening verse and four steps" width="200"></td>
    <td><img src="docs/images/read.png" alt="Read: Genesis 1 in the Berean Standard Bible" width="200"></td>
    <td><img src="docs/images/study.png" alt="Study: the TheosU course with its lesson list" width="200"></td>
    <td><img src="docs/images/journal.png" alt="Journal: past practice days" width="200"></td>
  </tr>
  <tr>
    <td><img src="docs/images/today-dark.png" alt="Today in dark mode with Read done" width="200"></td>
    <td><img src="docs/images/read-dark.png" alt="Read in dark mode" width="200"></td>
    <td><img src="docs/images/study-dark.png" alt="Study in dark mode" width="200"></td>
    <td><img src="docs/images/journal-day.png" alt="One journal day: each step and when it passed" width="200"></td>
  </tr>
</table>

<sub>Simulator screenshots, iPhone 18 Pro.</sub>

## The daily practice

A practice day runs from 04:00 to 04:00, so a late night still counts as the same day.

| Step | What it asks | When it passes |
|---|---|---|
| **01 Read** | Today's chapter, one chapter a day through the chosen book | You mark it read |
| **02 Pray** | Five minutes, aloud | Five minutes on the clock. Minutes of voice are counted as evidence; no audio is recorded or stored |
| **03 Questions** | Two multiple-choice questions on the chapter, written on the phone from the Berean Standard Bible text and checked against it. Falls back to fill-in-the-blank when the on-device model isn't available | Both answered correctly |
| **04 Response** | A line or two in your own words | At least four words, ties to today's passage, and isn't a near-copy of any response from the last 14 days |

Finishing all four marks the day done. The Today screen shows the last seven days as a strip of squares. There are no streaks, only counts.

## Also in the app

- **Prayer list.** Things to pray for, shown on the Pray screen. Swipe right when one is answered; answered prayers keep their date.
- **Study.** A TheosU course track: 30-minute timed sessions, notes under four prompts (main claim, supporting Scripture, what I still question, what I'll apply), recall questions built from your own notes, and reminders at 09:00 on Tuesday, Wednesday and Thursday.
- **Journal.** Looks back over past days: the passage, each step's time, and the full response.
- **Light and dark.** One paper-and-ink palette, serif for Scripture, monospaced labels.

## Principles

- **Scripture is quoted, never generated.** Questions are built from the real text of the passage. Nothing in the app speaks for God or acts as a pastor.
- **Private stays on the phone.** Prayers, responses and notes are stored on the device only. They never go into logs, notifications or analytics, and there is no server.
- **Hard to fake, not impossible.** The checks are there to make skipping deliberate. A self-built app can always be beaten, and that's accepted.

## Status

| Area | State |
|---|---|
| Practice day, four steps, Today, week strip | Built, simulator-tested |
| Reading plan and bundled BSB text | Built, simulator-tested |
| Prayer timer, voice minutes, prayer list | Built, simulator-tested |
| Questions and response check | Built, unit-tested |
| TheosU study track, notes, recall | Built, simulator-tested |
| Journal | Built, simulator-tested |
| Screen Time blocking, schedules, override, unlock | Not started; needs a paid Apple developer account |
| Weekly review, independent privacy review | Not started |

Nothing has run on a real iPhone yet.

## Built with

- SwiftUI and SwiftData, Swift 6 with strict concurrency, iOS 27
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `project.yml` is the source of truth, and the `.xcodeproj` is generated and ignored by git
- `FaithCore`, a local Swift package holding the logic, tested with Swift Testing on macOS
- SoundAnalysis, Natural Language and on-device Foundation Models where the phone supports them; nothing leaves the device

```
App/                  SwiftUI app: Today, Reading, Prayer, Questions, Response, Study, Journal
  Design/             Theme colours, type and button styles
  Storage/            SwiftData schema and the practice-day clock
Packages/FaithCore/
  FaithModels         Shared types: practice day, passage, question
  DayPolicy           Schedule boundaries and what's locked when
  PracticeGate        Question building and the response check
  Scripture           Bundled BSB text and lookup
  Study               Slot schedule and recall planning
  PrayerTiming        Voice detection and voiced-time counting
research/             Sourced feasibility notes (Screen Time, Bible text, YouVersion, TheosU)
.scratch/app-v1/      Spec and tickets
```

## Running it

You need Xcode 27 and XcodeGen (`brew install xcodegen`).

```bash
xcodegen generate
open SturdyFaith.xcodeproj
```

Pick an iPhone simulator and run the `SturdyFaith` scheme.

Run the logic tests (142 at the moment):

```bash
swift test --package-path Packages/FaithCore
```

### NIV (optional)

The app reads the Berean Standard Bible, which is bundled and works offline. To read the NIV (UK) instead, copy `Secrets.example.xcconfig` to `Secrets.xcconfig`, which git ignores, and add a YouVersion Platform app key. NIV text is only shown on screen. Questions and checks always use the BSB.

## Sources and credits

- **Berean Standard Bible.** Produced in cooperation with Bible Hub, Discovery Bible, unfoldingWord, Bible Aquifer, OpenBible.com and the Berean Bible Translation Committee, and dedicated to the public domain. See `Packages/FaithCore/Sources/Scripture/Resources/BSB-NOTICE.md`.
- **TheosU** course content stays on TheosU. The app links to it and keeps your own notes; it doesn't copy or store any course material.
- Decisions are logged in [`BRIEF.md`](BRIEF.md) and the plan is in [`PLAN.md`](PLAN.md).
