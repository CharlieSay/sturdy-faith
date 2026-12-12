# 04: Practice check: fill-in-the-blank questions and the response check

**What to build:** After reading, Charlie answers two fill-in-the-blank questions built from today's BSB passage, then writes a one-line response. The questions change daily. The response is rejected if it is too short, does not engage with the passage, or is close to a recent response, and the screen says why. Wrong answers can be retried. All the pass and fail logic lives in one pure module.

**Blocked by:** 03: Reading step with the bundled BSB

**Status:** ready-for-agent

- [ ] Two deterministic cloze questions are produced from the BSB text, blanking a distinctive word with distractors drawn from the passage. They are generated once per practice day and stored, so they are stable within a day and differ day to day.
- [ ] Questions pass only when every answer is correct, and a wrong answer can be retried after rereading (spec stories on retry).
- [ ] The response passes when it meets a minimum length, names the reference or contains a distinctive content word from the BSB or NIV text, and is not a near-duplicate of the last 14 practice days of responses.
- [ ] Each rejected response shows a plain reason: too short, does not refer to the passage, or too similar to a recent response.
- [ ] Seam 2 response cases pass: "foobar"; empty and too-short; exact repeat of yesterday; lightly edited repeat from 10 days ago (rejected); repeat from 15 days ago (allowed); reference named only; NIV-only word.
- [ ] Seam 2 other cases pass: wrong then right answers, and prayer elapsed time of 4:59 (fail) and 5:00 (pass).
- [ ] Response text is stored with the stronger data protection class and never appears in logs or notifications.
- [ ] Tests are table-driven Swift Testing using plain values and no mocks.
