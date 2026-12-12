# Bible-text licensing for a personal daily-passage iPhone app

Researched 2026-12-10. Personal, single-user, non-commercial, UK. Not legal advice.
VERIFIED = read on the primary page (URL given). UNVERIFIED/UNKNOWN = could not read or not stated.

## Summary (10 lines)
1. Any copyrighted translation (NIV, ESV, NLT, NKJV) is a licence risk for the on-device AI feature. Only public-domain or CC0 text is clean.
2. YouVersion's Developer Terms (updated 2026-08-17) bar using AI with the Tools to train models or to chat openly with a user. Using the Tools for other AI purposes needs YouVersion's written approval. VERIFIED.
3. YouVersion's caching guide: cache only as the Cache-Control header allows, never store text permanently, no bulk download. 5am offline for several days may therefore not be allowed. VERIFIED.
4. YouVersion exposes only highlights and notes (OAuth scopes). There is no reading-plan or history access. VERIFIED.
5. YouVersion sign-up is a free App Key from the Portal. No approval process is described. NIV is named as available. The ESV/NLT/NKJV/KJV list could not be read without a key. UNKNOWN.
6. The ESV API says AI systems may not use, access or process the ESV text. It also caps local storage at 500 verses or half a book. VERIFIED. The ESV is out for the AI feature.
7. API.Bible permits caching (refresh within 30 days). Sending copyrighted text to an LLM as prompt context is prohibited. Public-domain text such as the BSB is explicitly allowed in runtime LLM prompts. VERIFIED.
8. The BSB is CC0 (public domain since 2023-04-30). The WEB is public domain. Both are free for any use, AI included. VERIFIED.
9. Recommended design: show the user's preferred translation for reading, with licence-permitted caching. Run all AI (questions, answer checking) on the BSB or WEB text of the same passage.
10. Email YouVersion and Biblica/Tyndale before relying on any copyrighted text for AI. NLT and NKJV terms are UNVERIFIED.

## Comparison table

| Source | Translations | Offline / caching | AI use | Cost | Sources |
|---|---|---|---|---|---|
| YouVersion Platform (REST + Swift SDK) | "More than a thousand" versions, NIV named. Per-version licence agreements are accepted in the Portal. Full list UNVERIFIED (needs a key or the SPA Content Library page). ESV/NLT/NKJV/KJV: UNKNOWN | Cache per Cache-Control `max-age` only. No permanent storage, no bulk download. The Swift SDK caches for you. Multi-day offline is not clearly allowed | Terms: AI may not be used to train models or for open-ended chat. Other AI use of the Tools beyond code-writing and content generation needs written approval. Verbatim display via AI is allowed. On-device question generation: UNKNOWN, ask | Free App Key (the Swift quick start says "free") | developers.youversion.com/overview.md, /guides/caching.md, /sdks/swift/quick-start.md, platform.youversion.com/terms (text read from the site's JS bundle) |
| ESV API (Crossway) | ESV only | May store up to 500 verses or half a book locally, whichever is smaller. Clear the cache periodically. Mobile apps allowed under the same conditions | Prohibited: the text may not be used, accessed or processed by any AI system, including interpreting it or generating AI responses from it | Free for non-commercial use | esv.org/api/ |
| API.Bible (ABS) | 350+ CC and public-domain Bibles on all plans. Starter adds up to 3 copyrighted Bibles, each added individually. ESV not available. NIV not available for commercial licensing. NLT/NKJV: UNVERIFIED | Caching allowed. Refresh at least every 30 days (14 days recommended). Offline storage not addressed | Training or fine-tuning needs written consent from API.Bible and the rights holder. Sending copyrighted text to an LLM as prompt context is prohibited. Public-domain text (BSB) is allowed for display, caching and runtime LLM prompts | Starter free, 5K calls/month, non-commercial. Pro from $29/month | care.api.bible/article/401, /386, /405, /396, docs.api.bible/your-account/plans-pricing |
| BSB (Berean Standard Bible) | BSB | No restrictions. Bundle it in the app | None stated. Dedicated CC0, "all uses freely permitted" | Free | berean.bible/terms.htm |
| WEB (World English Bible) | WEB (modern English, public domain) | No restrictions. Bundle it in the app | Not stated. Public domain | Free | ebible.org/find/details.php?id=eng-web |
| KJV | KJV | Not checked (public domain in the US; see unknowns) | Not checked | Free | not fetched |
| NIV via Biblica | NIV | UNKNOWN | Biblica AI policy (effective 2026-06-01): AI use is only under an express licence, per a secondary summary. UNVERIFIED | UNKNOWN | biblica.com/permissions/ (not read in full) |
| NLT via Tyndale | NLT | UNKNOWN | No AI rule found. UNVERIFIED | Non-commercial tier per a third-party listing. UNVERIFIED | tyndale.com/permissions (not read) |

## Findings by question

### 1. YouVersion Platform
- Provides (VERIFIED, developers.youversion.com/overview.md): a REST API for licensed Bible versions, and SDKs for JavaScript, Swift, React, React Native and Kotlin.
- Swift SDK (VERIFIED, /sdks/swift/quick-start.md): SwiftUI views `BibleCardView`, `BibleReaderView`, `BibleTextView`. Needs the App Key set once at startup.
- Sign-up (VERIFIED): register the app on platform.youversion.com for an App Key sent in an `X-YVP-App-Key` header. Accept the licence agreement for each Bible version you want. No human approval step is described anywhere I could read. Whether some versions need publisher approval: UNKNOWN. A call with a dummy key returned "Invalid ApiKey", so the list needs a real key.
- Translations: the overview names NIV (VERIFIED). ESV, NLT, NKJV, KJV availability and any per-version restriction: UNVERIFIED. Check via the Bibles API (`/api/bibles`) once you hold a key, and the Licenses API (`/api/licenses`).
- Attribution (VERIFIED, /sdks/swift/guides/copyright-and-attribution.md): always show the version's copyright. `BibleCardView` and `BibleReaderView` do it automatically. `BibleTextView` does not, so you must fetch the version metadata and show its `copyright` or `promotionalContent`.
- Caching (VERIFIED, /guides/caching.md):
  - Reuse a response only for its `Cache-Control` `max-age`. If there is no header or no `max-age`, do not reuse it.
  - Caching is "not a license to keep a copy": no bulk downloads and no permanent storage of text.
  - Signed-in user data is `private`.
  - The Swift SDK already caches, so do not add a second cache.
  - There are no stated offline limits; the accepted licences govern. So "cache the next few days for the car" is only safe if the returned `max-age` covers it (UNKNOWN).
- AI clause (VERIFIED, Developer Terms "Artificial Intelligence", last modified 2026-08-17). In paraphrase:
  - You may use AI to write app code and to generate content.
  - You may not use the Tools with AI for open-ended chat with a user. The exception is retrieving and showing Scripture verbatim and 100% unaltered.
  - You may not use the Tools to train, develop, refine or improve any AI.
  - Anything else needs YouVersion's prior written approval.
  - "AI Technology" is defined to include machine learning and language models, with no carve-out for on-device processing.
  - Reading: on-device recall questions and answer checking are not clearly covered or excluded. Treat as UNKNOWN and ask. A free-form "explain this passage" chat would be blocked.
- Other terms worth knowing (VERIFIED): the licence covers developing and distributing your Application. Keep the key confidential. Keep usage reporting enabled. Rights in the Bible text itself come from the publishers (Third Party Rights clause). Either party can terminate on 30 days' notice.
- User data (VERIFIED, /sign-in-apis.md): OAuth scopes are `openid`, `profile`, `email`, `read_notes`, `write_notes`. The only data permission is `highlights`. Bookmarks are not supported. No reading plans or plan history are exposed.

### 2. Alternatives
- ESV API (VERIFIED, esv.org/api/):
  - Non-commercial use only, no charging, no ads, mainly personal, church and ministry use.
  - Include the copyright notice, label quotes "ESV", and link to esv.org.
  - Storage cap: 500 verses or half a book. One day's passage fits; a multi-day cache is fine if each is under the cap, but the cap applies to what is held locally.
  - AI: prohibited, including interpreting the text or generating responses from it. This rules out feeding ESV text to Foundation Models.
  - I could not open api.esv.org/docs/terms-of-use (404). The rules above come from esv.org/api/.
- API.Bible (VERIFIED, care.api.bible and docs.api.bible):
  - Open Access (public domain and CC) is on all plans. Copyrighted Bibles are "Standard Licence" and added one by one. Starter is non-commercial only.
  - A personal app fits the Starter plan: free, 5K calls/month, up to 3 copyrighted Bibles.
  - Attribution is required with every display of copyrighted text.
  - Web apps must integrate FUMS. Whether that applies to a native app: UNKNOWN.
  - Training, fine-tuning or improving a model needs written consent from both API.Bible and the rights holder.
  - Copyrighted text must not be sent to an LLM as prompt context (Express Licensing FAQ). Public-domain text and non-textual metadata may be.
- Public domain and open (VERIFIED):
  - BSB: dedicated to the public domain on 2023-04-30 under a CC0 dedication, all uses permitted. Credit is appreciated, not required. Derivatives that alter the text are asked not to use the Berean name.
  - WEB: public domain. "World English Bible" is a trademark of eBible.org, so do not use that name for an altered text.
  - KJV: not fetched. See unknowns for the UK point.
- NIV, NLT, NKJV direct from publishers: UNVERIFIED. Biblica's AI policy (effective 2026-06-01) appears to allow AI only under an express licence (secondary summary only). NLT: no AI rule found, terms not read. NKJV: nothing found.

### 3. Recommendation
Least-risk architecture:
1. Keep two text tracks per passage.
   - Reading text: the user's chosen translation, fetched and shown through its licensed route.
   - AI source text: the same passage in the BSB (modern, readable) or the WEB. Both are free to bundle and process on-device without any licence question.
2. The Foundation Models feature (recall questions, grading the user's answer) uses only the BSB/WEB text. Nothing copyrighted enters a prompt, so no provider's AI clause applies.
3. The recall questions and the grading should reference meaning, not quote the user's translation. Where wording matters, say "in the BSB".
4. Offline cache: bundle the whole BSB (and WEB if wanted) in the app. Offline then works at 5am with no provider rules to keep. For the user's copyrighted translation, cache only what that provider allows.
   - YouVersion: only within `max-age` (not a multi-day guarantee).
   - ESV: up to 500 verses locally, which is enough for a few daily passages.
   - API.Bible: refresh within 30 days.
5. Source choice for the reading text, in order:
   - If BSB or WEB is acceptable: use it for everything. Zero licensing risk, fully offline, AI works on the displayed text.
   - If the user wants NIV: YouVersion is the only route found here that names NIV. Get its written position on the on-device AI use before enabling AI on NIV text.
   - If the user wants ESV: use the ESV API for display only. AI stays on BSB/WEB.
   - NLT or NKJV: UNVERIFIED. Ask the publisher or check what YouVersion offers.
6. Later "explanations about books, themes and theology": generate from the model's own knowledge plus BSB/WEB text. Do not put copyrighted text into prompts. Label as generated (also required by Biblica's AI policy per a secondary source). Under YouVersion's terms, open-ended chat is barred, so keep it as one-shot generated notes unless YouVersion approves.
7. Do not pull the user's YouVersion plans or history. It is not available (only notes and highlights).

Where a translation's terms block the AI feature:
- ESV: explicitly blocked (AI may not process the text).
- API.Bible copyrighted Bibles: blocked as LLM prompt context.
- YouVersion copyrighted versions: unclear, and the "other uses need approval" wording makes it risky.
- Fallback in all cases: run the AI on the BSB/WEB parallel text.

## Open unknowns and questions to email

YouVersion (platform-support@youversion.com, the address named in the terms):
1. Is on-device generation of recall questions and grading of a user's written answer from a licensed passage permitted under the AI clause, or does it need written approval? If approval is needed, please give it for a personal, single-user, non-commercial app.
2. Which translations does my App Key cover (ESV, NLT, NKJV, KJV, NIV UK edition)? Any per-version approval?
3. Can I hold the next 3 to 7 days of passages offline for use in a car with no signal? What `max-age` do passage responses carry? Is the SDK's persistent cache acceptable?
4. Does a single-user, non-commercial, TestFlight/sideloaded app have any extra requirements (usage reporting, branding)?

Biblica (NIV, UK edition) and Tyndale (NLT):
5. Is the UK NIV on YouVersion covered by the 2026-06-01 AI policy? May on-device AI process it for private use?
6. Does the NLT API (api.nlt.to) permit on-device AI processing for personal use?

Crossway:
7. Is an on-device, no-server model "an AI system" for the ESV clause? Likely yes. Ask only if the ESV is the strong preference.

API.Bible:
8. Does FUMS apply to a native iOS app? Does the Starter plan allow multi-day offline storage?

Unverified items I did not resolve:
- YouVersion terms text came from the Portal's JS bundle (`TermsOfServiceModal`), not a rendered page. The rendered page could differ.
- KJV in the UK: UK letters patent over the KJV text is a known issue but I did not verify it. A personal private app is unlikely to matter, but check before shipping KJV text.
- NKJV: no terms found. NLT API terms not read.
- Biblica's AI policy: only a search summary, not the page itself.
