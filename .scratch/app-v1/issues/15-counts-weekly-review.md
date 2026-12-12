# 15: Counts and weekly review

**What to build:** A counts screen shows days practised this month, plus weekly voice-minutes, overrides and lessons done. A missed day is just a missed day with no shame. There are no streaks, scores, levels or badges. On Monday at 09:00 a generic reminder prompts a five-minute look at the week.

**Blocked by:** 07: TheosU track; 13: Override; 14: Practice unlocks the block

**Status:** ready-for-agent

- [ ] Days practised this month is shown, derived on read from stored data and not kept as a separate counter.
- [ ] Weekly voice-minutes, overrides and lessons done are shown for the current week.
- [ ] Week and month boundaries follow the practice day and local time, with table-driven tests including a UK daylight-saving week.
- [ ] No streak, score, level or badge appears or is stored anywhere, and a missed day shows as a miss and nothing more.
- [ ] A generic reminder fires on Monday at 09:00 with no content (simulator for scheduling; device for delivery).
- [ ] The counts screen is plain: tables and lists on the background, no gradient hero cards.
