# 02: Day policy rules and their tests

**What to build:** A pure function that takes the current instant, time zone, schedule, practice completion, override requests and Screen Time authorisation status, and returns a block plan. For each group (feeds and games, Slack, WhatsApp) it says whether the group is blocked now and why. It also gives the next boundary instant and whether protection is off. Nothing else in the app decides blocking rules.

**Blocked by:** 01: App skeleton that runs in the simulator, with tests

**Status:** ready-for-agent

- [ ] Feeds and games are unblocked only between 08:30 and 20:00 and only when the practice is complete; otherwise the reason is reset, awaiting practice, before 08:30 or evening (spec: Day Policy rules).
- [ ] Slack is unblocked between 08:30 and 20:00. WhatsApp is unblocked from 08:30 until the next 04:00 reset.
- [ ] An override unblocks every group from requested-at plus 15 minutes until requested-at plus 30 minutes. A cancelled override has no effect.
- [ ] The output includes the next boundary instant and a flag for protection off when authorisation is missing.
- [ ] Seam 1 boundary cases pass: 03:59 and 04:00, 08:29 and 08:30, 19:59 and 20:00.
- [ ] Seam 1 practice cases pass: done at 05:30, 10:00, 19:30 and 21:00, plus a missed day and Sunday.
- [ ] Seam 1 override cases pass: pending, active, expired, cancelled, and an override running across 20:00.
- [ ] Seam 1 clock cases pass: time-zone change mid-day, UK daylight-saving change in March and in October, and authorisation revoked. All tests are table-driven Swift Testing with plain values and no mocks.
