# 03: Reading step with the bundled BSB

**What to build:** Charlie sets the Bible book he is currently studying. Each practice day the app shows the next chapter of that book, one chapter per practice day, in the Berean Standard Bible. The full text is bundled, so reading works offline. The screen shows the BSB attribution and public-domain note.

**Blocked by:** 01: App skeleton that runs in the simulator, with tests

**Status:** ready-for-agent

- [ ] Charlie can set and change the current book (spec: reading plan follows the TheosU book).
- [ ] The chapter shown advances by one on each new practice day, using the 04:00 practice day, and stays the same within a day. This rule has table-driven tests.
- [ ] The full BSB is bundled in the app and a chapter displays with airplane mode on (simulator).
- [ ] The BSB attribution and public-domain note are visible on the reading screen.
- [ ] Reading the passage can be marked as done for the practice day, and that mark is stored.
- [ ] A book finishing rolls over in a defined way and is covered by a test (for example the last chapter followed by a prompt to choose the next book).
