# 06: AI-generated multiple-choice questions on the phone

**What to build:** Each practice day the app asks Apple's on-device model for two multiple-choice questions about today's BSB passage and stores them. They are clearly labelled as generated and based on the BSB. If the model is unavailable, refuses, or gives bad output, the app falls back to the fill-in-the-blank questions so the practice is never blocked by an AI problem. Charlie reviews the quality on his phone.

**Blocked by:** 04: Practice check: fill-in-the-blank questions and the response check

**Status:** ready-for-agent

- [ ] Questions come from the BSB text only. NIV text is never passed to any model.
- [ ] Questions are generated once per practice day and stored, so reopening the app shows the same two questions.
- [ ] Each question has an answer key and passes through the same gate as the cloze questions.
- [ ] Generated questions are labelled as generated and based on the BSB.
- [ ] Output is validated, and unavailable, refused or malformed output falls back to the cloze questions without any error blocking Charlie. The fallback path has a test using plain values.
- [ ] Device-only check: generation works on the phone, and the fallback fires when the model is turned off or unavailable. Record the result as device-verified, simulator-only or untested.
- [ ] Device-only check: Charlie reviews a week of generated questions for quality and records a verdict.
