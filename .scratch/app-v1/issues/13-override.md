# 13: Override

**What to build:** When Charlie really needs an app, he can request an override. After a 15-minute wait it unlocks every group for 15 minutes, then everything re-blocks. He can cancel during the wait, and each override is counted. It works with the app closed and the phone locked.

**Blocked by:** 12: Slack and WhatsApp groups and the rest of the schedule

**Status:** ready-for-agent

- [ ] Requesting an override starts a visible 15-minute wait, and nothing unlocks during it (device).
- [ ] After the wait, every group unlocks for 15 minutes and then re-blocks automatically (device).
- [ ] The start and the end both happen with the app closed and the phone locked (device).
- [ ] Charlie can cancel during the wait and a cancelled override has no effect and is not counted as used.
- [ ] Each override that reaches its start is counted and stored for the weekly review.
- [ ] An override across 20:00 behaves as the day policy says, and the policy tests already cover it.
- [ ] The result of the 15-minute minimum schedule interval check is recorded as device-verified, simulator-only or untested.
- [ ] Whether the shield action can start an override is noted, and the default stays requesting it in the app.
