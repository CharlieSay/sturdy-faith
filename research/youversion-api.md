# YouVersion Platform API for NIV UK (ticket 09)

Researched 2026-12-10 from primary sources: YouVersion's developer docs, its official Swift SDK and its official agent-skills repo.
VERIFIED = read in a primary source (link given). UNVERIFIED = inferred, needs a real App Key to confirm.
No App Key yet, so no live request has been made.

## Summary
1. Endpoint (VERIFIED): `GET https://api.youversion.com/v1/bibles/{bible_id}/passages/{BOOK}.{chapter}` returns a whole chapter. The app sends `format=html&include_headings=false&include_notes=false`.
2. Auth (VERIFIED): App Key in the `X-YVP-App-Key` header. A free key comes from the Portal. Each Bible version's licence must also be accepted there.
3. NIV UK version ID: **113** (UNVERIFIED for the API). It is NIVUK's id on bible.com. The Platform uses bible.com ids: its BSB, 3034, deep-links to `bible.com/versions/3034`. Confirm with `GET /v1/bibles?language_ranges[]=en` once the key exists. NIV (US) is 111 (VERIFIED, official skills repo).
4. Key in a client app (VERIFIED): yes, it is designed for that. YouVersion's own skills repo says "App keys are NOT secrets; they can be included in source code". Their Swift SDK puts the key in the app's `init()`. The Developer Terms still ask you to keep it confidential, so it stays out of git (gitignored `Secrets.xcconfig`). No backend is needed.
5. Caching (VERIFIED): reuse a response only for `Cache-Control` `max-age` less `Age`. No header or no `max-age`, `no-store`/`no-cache`, or a 5xx means don't reuse it. No bulk download and no permanent storage. The real `max-age` on NIV passages is UNKNOWN until a key exists. It decides whether a 05:00 offline read works.
6. Rate limits (VERIFIED, no numbers): applied per App Key at the edge. A `429` comes back as `text/plain` with `Retry-After`. No figure is published.
7. Attribution (VERIFIED): always show the version's copyright. Use the `copyright` field of `GET /v1/bibles/{id}`, falling back to `promotional_content`. If both are missing, show an error rather than the text without attribution.
8. Verse numbers: `format=text` returns the chapter as one string with no verse numbers (VERIFIED). `format=html` marks verses with `<span class="yv-v" v="N"></span><span class="yv-vlbl">N</span>`. That markup comes from the official Swift SDK's parser tests, not the REST reference, so it is a stable-looking but undocumented contract.

## Details and sources

### Fetching a chapter
- Base URL `https://api.youversion.com/v1`. Header `X-YVP-App-Key`. Passage IDs are USFM: `JHN.3` is a whole chapter, and a range cannot cross chapters. https://developers.youversion.com/api-usage.md
- Passage endpoint and its query parameters (`format` = `text` or `html`; `include_headings` and `include_notes` default to true for a chapter and apply only to HTML). Response body `{ id, content, reference }`. https://developers.youversion.com/api/bibles
- Version metadata `GET /v1/bibles/{id}` returns `copyright`, `promotional_content`, `title`, `abbreviation` and `youversion_deep_link`. A version the key isn't licensed for returns `403`, for metadata and passages alike. https://developers.youversion.com/api/bibles , https://developers.youversion.com/error-codes.md
- Verse markup: `Tests/YouVersionPlatformCoreTests/BibleTextNodeTests.swift` in https://github.com/youversion/platform-sdk-swift . The SDK itself fetches chapters as `format=html` (`Sources/YouVersionPlatformCore/APIs/Bible/BibleVersionAPI.swift`).

### Version ID
- bible.com lists NIVUK, "New International Version (Anglicised)", as version 113: https://www.bible.com/versions/113 . The Platform's BSB (3034) has `youversion_deep_link` `https://www.bible.com/versions/3034`, so the ids look shared. The official skills repo warns that the API response for your key is the only authority on ids: https://github.com/youversion/platform-skills/blob/main/skills/youversion-platform-api/SKILL.md
- So 113 is in the code (`App/Features/Reading/NIVConfiguration.swift`) with a TODO. If it's wrong, the API returns 403/404, the app falls back to the BSB, and nothing breaks.

### App Key in the client
- "App keys are NOT secrets; they can be included in source code." The same file notes the font stylesheet takes the key as a URL query parameter in browsers. https://github.com/youversion/platform-skills/blob/main/skills/youversion-platform-api/SKILL.md
- The Swift quick start configures the key inside the app (`YouVersionPlatformConfiguration.configure(appKey:)`) and calls it a "free App Key". https://developers.youversion.com/sdks/swift/quick-start.md
- The Developer Terms ask that the key be kept confidential (see `research/bible-content.md`, read from https://platform.youversion.com/terms). The key goes into the built app's Info.plist, which is fine for a personal sideloaded app. It is never committed.

### Caching
- https://developers.youversion.com/guides/caching.md : use `max-age` less `Age`; with no `Cache-Control` or no `max-age`, don't reuse. `private` means on-device only, which is fine here. `no-cache`/`no-store` mean request again. Never store a 5xx. Follow `Vary`. The app always sends the same headers, so one entry per URL is enough. "Caching is not a license to keep a copy … don't store Bible text permanently."
- The official Swift SDK falls back to a default lifetime when `max-age` is missing (`CachedBibleContent.swift`). The guide says not to reuse in that case, and the app follows the guide.

### Errors and rate limits
- 401 means a missing or invalid key. 403 means the version isn't licensed to the key. 412 means the app is archived. 429 is plain text with `Retry-After`. For 5xx, retry with backoff. https://developers.youversion.com/error-codes.md

### AI use (unchanged from research/bible-content.md)
The Developer Terms bar using the Tools with AI for open-ended chat or model training, and need written approval for other AI uses. The app never gives NIV text to any model. Questions come from the bundled BSB only.

## What the app does (as built)
- `NIVClient` (App/Features/Reading) fetches the chapter (HTML) and the version metadata in parallel. It uses an ephemeral `URLSession` with no URL cache and no waiting for connectivity, an 8 s request timeout and a 12 s total timeout.
- `HTTPCacheLifetime` (Scripture package, tested) turns the headers into an expiry, or "don't store". The chapter is kept until the earlier of the two responses' expiries.
- `NIVCache` keeps the verses and attribution in SwiftData until expiry. Expired entries are deleted on the next read and are never served.
- On any failure (no key, offline, timeout, 401/403/404/429/5xx, no verse markers, no attribution) the reading screen shows the BSB with its attribution, and nothing is logged.
- NIV text is never passed to a model, question builder or log. `TodaysPassage.cachedNIV` is for display and plain word-matching only.

## Open, needs a key
1. Confirm version 113 is NIVUK and licensed: `curl -H "X-YVP-App-Key: $KEY" "https://api.youversion.com/v1/bibles?language_ranges[]=en"`.
2. Read the real `Cache-Control` on `GET /v1/bibles/113/passages/JHN.3?format=html`. If `max-age` is under a day, NIV text fetched the night before won't be there at 05:00 offline, and the BSB is shown.
3. Check that the HTML still uses `yv-v`/`yv-vlbl` markers. If not, the parser returns no verses and the app falls back to the BSB.
4. Device check: a real fetch over mobile data at a typical morning time. Record it as device-verified, simulator-only or untested. Currently **untested**.
