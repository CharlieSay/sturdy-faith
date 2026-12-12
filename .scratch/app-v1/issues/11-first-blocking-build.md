# 11: First blocking test build, run for three nights

**What to build:** Charlie chooses his feed apps and sites, and his games, with Apple's picker. They are blocked from 04:00. A temporary "done" button releases them after 08:30 and they are blocked again at 20:00. The blocked-app screen calmly says why and when it lifts. The block is rebuilt whenever the app opens, and a clear notice appears if Screen Time access has been revoked. Charlie runs this for three nights and records what happens.

**Blocked by:** 02: Day policy rules and their tests; 10: Install on the phone with the Screen Time permission set up

**Status:** ready-for-agent

- [ ] Charlie can pick feed apps and sites, and a separate games group, with the picker, and change them later (device).
- [ ] Both groups are blocked from 04:00, using the day policy and no blocking rule of their own in the adapter or extensions (device).
- [ ] The temporary done button releases the groups only after 08:30, and they re-block at 20:00 (device).
- [ ] The blocked-app screen says calmly why the app is blocked and when it lifts, with no content shown (device).
- [ ] Opening the app recomputes and reapplies the correct block, and a revoked-permission notice is shown when access is off (device).
- [ ] Three nights in a row pass, including one restart and one night in Low Power Mode, with each night's result recorded (device).
- [ ] The report states whether the Safari app itself can be blocked, recorded as device-verified, simulator-only or untested (device).
- [ ] Notes on callback reliability and on the 15-minute minimum schedule interval are written up for the override ticket.
