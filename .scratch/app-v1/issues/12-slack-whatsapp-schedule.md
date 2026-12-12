# 12: Slack and WhatsApp groups and the rest of the schedule

**What to build:** Slack and WhatsApp become their own groups with their own timing. Both unlock at 08:30 whether or not Charlie has practised. Slack is blocked again at 20:00, and WhatsApp stays unlocked until the next 04:00 reset. The schedule follows local time after a time-zone change. A generic notification at 04:05 prompts Charlie to open the app if the reset did not fire. Slack is his work tool, and the app only blocks it outside working hours.

**Blocked by:** 11: First blocking test build, run for three nights

**Status:** ready-for-agent

- [ ] Charlie can choose Slack and WhatsApp as separate groups with the picker (device).
- [ ] Both are blocked from 04:00 and unlock at 08:30 with no practice needed (device).
- [ ] Slack re-blocks at 20:00 and WhatsApp stays unlocked until the next 04:00 (device).
- [ ] After a time-zone change the schedules are registered again for local time (simulator for logic; device for the real change).
- [ ] A generic notification at 04:05 appears with no content, and tapping it opens the app, which recomputes the block (device).
- [ ] The blocking plan for all groups still comes only from the day policy, and nothing in the extensions decides anything.
- [ ] Calls, texts, Maps and apps outside the groups stay usable (device).
