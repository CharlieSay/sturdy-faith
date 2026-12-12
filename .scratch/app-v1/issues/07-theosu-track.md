# 07: TheosU track

**What to build:** A study section for the TheosU course "Books of the Bible", with 62 lessons that Charlie ticks off by hand. The next lesson is shown with a button that opens the TheosU app or the course page. On Tuesday, Wednesday and Thursday at 09:00 a generic reminder fires. A 30-minute timer runs the session, and afterwards Charlie answers four prompts that are saved on the phone. The app never logs in to TheosU or scrapes it.

**Blocked by:** 01: App skeleton that runs in the simulator, with tests

**Status:** ready-for-agent

- [ ] The course "Books of the Bible" has lessons numbered 1 to 62, each ticked by hand. Progress is labelled as self-reported.
- [ ] The next unticked lesson is shown with a button that opens the TheosU app, or the course page at https://my.theosu.ca/programs/books-of-the-bible when the app is not installed (device for the app hand-off).
- [ ] Generic reminders fire at 09:00 on Tuesday, Wednesday and Thursday, with text that shows no content (simulator for scheduling; device for delivery).
- [ ] A 30-minute study timer runs and ends with a clear finish.
- [ ] After a session four prompts are saved with a timestamp and duration: main claim, supporting Scripture, what I still question, what I will apply. They use the stronger data protection class.
- [ ] There is no login, scraping, video embedding or sync, and no TheosU content is sent to any model.
- [ ] Study is kept separate from the daily practice and does not count as Bible reading or prayer.
