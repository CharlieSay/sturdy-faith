# 16: Independent privacy and failure-case review

**What to build:** A review done by a reviewer who did not write the code, covering privacy and the ways the app can fail. It checks that no prayer, response or note content leaks anywhere, that data protection is set as designed, and that the failure cases behave on the real phone. It reports findings and does not quietly fix them.

**Blocked by:** 15: Counts and weekly review

**Status:** ready-for-agent

- [ ] No prayer, response or note content appears in logs, notifications, crash output or analytics, and no analytics SDK is present.
- [ ] Shared enforcement state uses the protection class that allows reading while the phone is locked after first unlock. Responses, notes and prayer evidence use the stronger class.
- [ ] All notifications are generic and show nothing on the lock screen that reveals content (device).
- [ ] No audio is stored and no transcript exists, and the microphone indicator is always visible while listening (device).
- [ ] NIV text is cached only as the headers allow and is never given to a model. Generated questions are labelled as generated.
- [ ] Failure cases are run on the phone and recorded: restart, app killed, missed 04:00 callback, revoked Screen Time access, Low Power Mode, no signal at 05:00, model unavailable, and time-zone change (device).
- [ ] Each check is recorded as device-verified, simulator-only or untested, and bypass by revoking access or deleting the app is noted as known.
- [ ] Findings are written up with severity, and nothing is marked done until Charlie has read them.
