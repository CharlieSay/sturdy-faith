# 08: Recall questions from your own notes

**What to build:** At the start of each study slot the app asks Charlie two questions drawn from his own past session notes, so earlier lessons stick. The on-device model writes them. If it is unavailable, the app re-asks a past "main claim" instead. All of this stays on the phone.

**Blocked by:** 07: TheosU track

**Status:** ready-for-agent

- [ ] At the start of a study slot, two recall questions appear, drawn from past session notes.
- [ ] Questions are generated with the on-device model only, and note content is never sent off the phone or logged.
- [ ] If the model is unavailable, refuses or gives bad output, the app re-asks a past main claim instead. The fallback has a test using plain values such as "foobar".
- [ ] With no past notes yet, the slot starts normally without recall questions.
- [ ] Recall questions can be skipped without blocking the study session, as study is separate from the daily unlock.
- [ ] Device-only check: on-device generation works on the phone, and Charlie records question quality as device-verified, simulator-only or untested.
