# 01: App skeleton that runs in the simulator, with tests

**What to build:** A SwiftUI app that launches in the iOS simulator and shows a simple home screen. The pure logic lives in a separate local Swift package so it can be tested without the app. The app knows the practice day runs from 04:00 to 04:00, and a SwiftData store is set up and opens cleanly. This is the base every other ticket builds on.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] The app builds and launches on an iOS simulator and shows a home screen (simulator).
- [ ] Pure logic sits in a local Swift package that the app depends on, with no Apple UI framework imports in it.
- [ ] Swift Testing runs from the command line and from Xcode, and one passing sample test proves the setup (simulator).
- [ ] A practice-day helper maps any instant and time zone to a practice day, with tests at 03:59 and 04:00 (spec: practice day).
- [ ] A SwiftData store is created and a stored value survives an app relaunch (simulator).
- [ ] The store location is chosen so it can later move to the shared App Group container without changing the model.
- [ ] No analytics SDK is added and nothing logs content.
