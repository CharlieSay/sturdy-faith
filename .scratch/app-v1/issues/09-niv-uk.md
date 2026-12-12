# 09: NIV UK through YouVersion

**What to build:** Today's passage is shown in NIV UK, fetched through the YouVersion Platform, with the required attribution. The text is cached only for as long as the response headers allow. If the NIV cannot be fetched, the BSB is shown instead, so the practice never stops for lack of signal. Two open questions are flagged for Charlie rather than solved with a backend.

**Blocked by:** 03: Reading step with the bundled BSB

**Status:** ready-for-agent

- [ ] The passage is fetched as NIV UK and shown with the required attribution.
- [ ] Cached text is kept only up to the `Cache-Control` max-age and is not served after it expires. This has a test using plain values.
- [ ] Offline, an error or a timeout falls back to the BSB without blocking the practice (simulator).
- [ ] Confirm the NIV UK version ID on YouVersion and write it into the ticket comments.
- [ ] Find out whether the YouVersion App Key is designed for client use. If it is not, flag it to Charlie in the ticket comments and do not build a backend.
- [ ] NIV text is never given to any model and never written to logs.
- [ ] Device-only check: a real fetch over mobile data at a typical morning time, recorded as device-verified, simulator-only or untested.
