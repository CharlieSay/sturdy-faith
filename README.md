<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/banner-dark.svg">
  <img alt="Sturdy Faith: read, pray, respond" src="docs/images/banner-light.svg" width="100%">
</picture>

Sturdy Faith is a personal iPhone app for time with Jesus before the morning scroll.

1. **Read.** Tap a verse in today’s chapter to keep it. Pick a different book whenever you want. Miss a day and the next chapter waits for you.
2. **Pray.** Spend five minutes in prayer. Pause and resume when interrupted. Voice activity is counted separately on the phone. No audio is saved. If the microphone is unavailable, use the timer alone.
3. **Respond.** Write one thing you’ll do today. It stays beside the verse on Today. The app checks for simple repeats and copied text. Only you know whether you followed through.

A new day starts at 04:00 local time. Journal keeps the passage, prayer time and response. Today shows the last seven days without a streak.

[TheosU · Books of the Bible](https://my.theosu.ca/programs/books-of-the-bible) opens from Today. Sign-in, playback and course progress stay with TheosU.

<p>
  <img src="docs/images/today.png" width="23%" alt="Today with the opening verse and TheosU link">
  <img src="docs/images/read.png" width="23%" alt="Choosing Genesis 1:3">
  <img src="docs/images/prayer.png" width="23%" alt="Prayer timer before starting">
  <img src="docs/images/action.png" width="23%" alt="Today after saving a response">
</p>

[Journal](docs/images/journal.png) · [One day](docs/images/journal-day.png) · iPhone 18 Pro Max simulator with sample data

## On the phone

The app uses local SwiftData storage. The bundled Berean Standard Bible works offline. You can read NIV UK with a compatible YouVersion key. Today and Respond quote the BSB.

**Screen Time is still planned.** The schedule has logic tests. This build cannot block another app.

## Running it

You need Xcode 27 and XcodeGen (`brew install xcodegen`).

```bash
xcodegen generate
open SturdyFaith.xcodeproj
```

Pick an iPhone simulator and run the `SturdyFaith` scheme.

Run the logic tests

```bash
swift test --package-path Packages/FaithCore
```

For optional NIV access, copy `Secrets.example.xcconfig` to `Secrets.xcconfig` and add your YouVersion app key. Confirm version access before relying on it.

## Credits

- **Berean Standard Bible.** Produced in cooperation with Bible Hub, Discovery Bible, unfoldingWord, Bible Aquifer, OpenBible.com and the Berean Bible Translation Committee, and dedicated to the public domain. See `Packages/FaithCore/Sources/Scripture/Resources/BSB-NOTICE.md`.
