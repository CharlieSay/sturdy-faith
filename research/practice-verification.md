# Practice verification: technical feasibility (researched 2026-12-10)

Legend: VERIFIED = read on a primary Apple page this session (URL given). UNVERIFIED = not confirmed from a primary source. UNKNOWN = could not be determined.
Current OS: iOS 27.0 shipped 2026-09-14; 27.1 shipped 2026-10-22 (iPhone Duo first); 27.2 was expected after that, current status UNKNOWN. Source: MacRumors (secondary), https://www.macrumors.com/2026/10/22/apple-releases-ios-27-1/

## Summary (10 lines)
1. "Was a human voice present for ~N of M minutes, nothing stored" is feasible on-device with AVAudioEngine tap + SoundAnalysis or your own energy/VAD; buffers are processed in memory and discarded.
2. Detection need not use words, so speaking in tongues is fine for VAD/classifier approaches. Speech-to-text (SFSpeechRecognizer, SpeechTranscriber) is the wrong tool for that: it needs a supported language locale and returns text.
3. SpeechDetector (iOS 26+) is a real VAD module, but it must run alongside a SpeechTranscriber/DictationTranscriber, and its documented `results` only expose errors. Not a clean standalone VAD. Prefer SoundAnalysis or own VAD.
4. SoundAnalysis built-in classifier (version1, "300+" classes, on-device) very likely has speech-type labels, but I could not verify the exact label strings from a primary page. Read `knownClassifications` at runtime to confirm in 5 minutes.
5. Live voice vs podcast/sermon on the car speaker: NO public Apple API for speaker diarisation or voiceprint was found; a forum thread asks whether iOS 27 adds it and found nothing in the WWDC26 catalogue. Be honest: this cannot be reliably separated with Apple frameworks. Mitigate by behaviour (see recommendation) or ship your own Core ML speaker-embedding model.
6. Locked-screen capture is supported: `audio` in UIBackgroundModes + active record/playAndRecord session, started in the foreground. One 2026 forum thread reports a SIGKILL after ~50s on iOS 26.5 with no resolution, so a 15-min locked run must be tested on device.
7. App Review is irrelevant for a personal build (Xcode/TestFlight-internal); the mic indicator will show; permission needs NSMicrophoneUsageDescription.
8. Foundation Models: on-device LLM, iOS 26+, iPhone 15 Pro or later, 4,096-token window; fine for generating 2-3 recall questions from a short passage; judging "engages with the passage and differs from recent entries" is plausible but a small model, so treat as a soft signal, not a gate. Guardrails can over-block personal/emotional text.
9. Cheap non-AI checks do most of the anti-fake work: required passage word quoted, minimum length, normalised string/embedding similarity vs last N responses (NLEmbedding), all offline.
10. Privacy: everything above runs locally. Only PrivateCloudComputeLanguageModel (iOS 27, optional, entitlement-gated) leaves the device; avoid it.

## Approaches table
| Approach | What it proves | How to cheat it | Privacy | Device / OS | Sources |
|---|---|---|---|---|---|
| A. AVAudioEngine input tap + own energy/zero-crossing VAD | Some mic energy in speech-like patterns for N of M min | Play any audio; tap table; hum; white noise | Fully local, in-memory buffers; store nothing | Any iPhone, iOS 13+ | UNVERIFIED (standard API, not re-read this session) |
| B. SoundAnalysis SNClassifySoundRequest(.version1) on a live stream | Classifier labels "speech"-like for N of M min (non-word based) | Playback of podcast/sermon (it labels speech from any source); a recording of yourself | Documented as Core ML-based; local. Audio never needs to leave device | iOS 13+; 300+ classes per WWDC21 | https://developer.apple.com/tutorials/data/documentation/soundanalysis/snclassifysoundrequest.json (VERIFIED: availability, `knownClassifications` is runtime-only) ; label strings UNVERIFIED |
| C. Speech: SpeechAnalyzer + SpeechDetector (+ transcriber) | VAD from Apple model, tied to transcriber | Same as B | On-device assets (downloaded); `requiresOnDeviceRecognition` is for the older API | iOS 26+ | https://developer.apple.com/tutorials/data/documentation/speech/speechdetector.json (VERIFIED: "performs voice activity detection", only with a transcriber, results only report errors) |
| D. SFSpeechRecognizer with `requiresOnDeviceRecognition = true` | Recogniser heard words of a supported locale | Read any text aloud; tongues produce junk or nothing, so this blocks the real use case | Audio kept on device if `supportsOnDeviceRecognition` | iOS 13+ | https://developer.apple.com/tutorials/data/documentation/speech/sfspeechrecognitionrequest/requiresondevicerecognition.json (VERIFIED) |
| E. SpeechTranscriber (iOS 26) | Same as D, newer model | Same as D | Local, models via AssetInventory | iOS 26+ | https://developer.apple.com/tutorials/data/documentation/speech/speechanalyzer.json (VERIFIED) ; behaviour on glossolalia UNKNOWN |
| F. Voiceprint / diarisation to separate live user from playback | Would prove "his" voice | Replay his own recorded voice | n/a | No public Apple API found | UNVERIFIED; forum: https://developer.apple.com/forums/thread/829621 |
| G. Custom Core ML speaker-embedding model, enrolled once, on-device | Voice resembles enrolled user | Replay of his own recording; model must be sourced/trained by you | Local | Core ML, any recent iPhone | UNKNOWN feasibility on iPhone for 15-min background; design only |
| H. Foundation Models: generate recall questions | Forces passage-specific engagement before/after prayer | Looking up the answer in the passage while reading; answering generically | Local on-device model | iOS 26+, Apple Intelligence devices | URLs in section 3 below |
| I. Foundation Models: judge one-line response | Soft check: references passage, not generic | Pasting plausible LLM text; model may pass fluent nonsense or block emotional text | Local | same | same |
| J. Required-reference + similarity (NLEmbedding, string distance) | Response contains passage-specific token; differs from prior days | Paraphrase yesterday's entry; copy a word from passage | Local | NLEmbedding iOS 13+; NLContextualEmbedding iOS 17+ | https://developer.apple.com/tutorials/data/documentation/naturallanguage/nlembedding.json (VERIFIED) ; .../nlcontextualembedding.json (VERIFIED) |

## 1. Voice activity detection details
- SoundAnalysis: `SNClassifySoundRequest(classifierIdentifier: .version1)` is the built-in model; `knownClassifications` returns all labels and "can only be read at runtime". Introduced iOS 13. VERIFIED: https://developer.apple.com/tutorials/data/documentation/soundanalysis/snclassifysoundrequest.json
- WWDC21 session 10036 describes 300+ built-in categories incl. human sounds (vocalizations, respiratory, group activities). VERIFIED via search snippet: https://developer.apple.com/videos/play/wwdc2021/10036 . I did not find a primary page listing label strings. A third-party App Store listing shows "speech", "whispering", "babble", "crowd", "chatter"; treat as UNVERIFIED.
- Risk for tongues: classifier was trained on language-like speech and general vocalization; glossolalia may score as "speech", "singing", "chant" or "babble". UNKNOWN. Test by recording him praying and logging the top labels per second; then whitelist a label set (speech/whispering/singing/chant/babble...) rather than only "speech".
- SpeechDetector: VERIFIED as a VAD module, `SensitivityLevel` (docs recommend `.medium`), "only works alongside a SpeechTranscriber or DictationTranscriber", `results` only support error handling per page. Time ranges not documented. https://developer.apple.com/tutorials/data/documentation/speech/speechdetector.json
- SpeechAnalyzer: iOS 26.0+, async-sequence based, concurrent-analysis limit throws `insufficientResources`. VERIFIED: https://developer.apple.com/tutorials/data/documentation/speech/speechanalyzer.json
- Word-based recognition fails the tongues use case by design. Whether SpeechTranscriber emits anything for glossolalia: UNKNOWN (test).
- Live vs playback: no Apple API distinguishes them. Options: (a) check `AVAudioSession.isOtherAudioPlaying` and refuse/pause while other audio is playing (API is long-standing; not re-read this session, UNVERIFIED); (b) require a pause-media step before start; (c) own speaker model (row G). A determined cheater can still play a recording of himself praying; accept this.
- Nothing stored: process each AVAudioPCMBuffer in the tap callback, keep only counters (seconds-of-speech per minute). No file writes. This is a design property, not an API guarantee.

## 2. Locked-screen / background capture
- VERIFIED: add `audio` to UIBackgroundModes to keep recording when the screen locks; user must grant mic permission; `playAndRecord` recommended over `record` (record silences all output); phone calls/alarms can still interrupt. https://developer.apple.com/tutorials/data/documentation/avfaudio/avaudiosession/category-swift.struct/record.md
- VERIFIED (Apple DTS, iOS 26.5 forum thread): supported path = audio background mode + active session, session activated only while the app is in the foreground; `backgroundTimeRemaining` is infinite with an active audio session; an unexplained SIGKILL at ~50s was reported by one developer, unresolved at time of reading. https://developer.apple.com/forums/thread/826462
- Implication: start session in foreground with a visible "Start praying" button; handle `AVAudioSession.interruptionNotification` (calls, Siri, nav prompts from CarPlay/Maps) by pausing and resuming; log a gap, do not fail the day. Interruption behaviour in a car with navigation audio: UNKNOWN, test.
- Mic indicator (orange dot) shows while capturing: expected iOS behaviour, UNVERIFIED this session.
- App Review: not applicable for a personal install (direct Xcode install or TestFlight internal). If ever submitted, background `audio` mode must be justified by actual audio functionality; apps using it only to keep the app alive are at risk. UNVERIFIED (App Store Review Guidelines not fetched).
- Free-account sideloads expire after 7 days; paid developer program avoids that. UNVERIFIED this session.

## 3. Foundation Models
- On-device model: `SystemLanguageModel`, iOS 26.0+, "on-device text foundation model that powers Apple Intelligence". Three model versions: 26.0-26.3, 26.4, 27.0; the model changes with OS updates, no pinning API. VERIFIED: https://developer.apple.com/tutorials/data/documentation/foundationmodels/systemlanguagemodel.json ; https://developer.apple.com/forums/thread/833642 (Apple engineer reply: no version pinning, use Evaluations framework to catch regressions)
- Device requirement: Apple Intelligence-capable. Apple's page lists iPhone 15 Pro/Pro Max and later (16/16e/16 Plus, 17 line, Air, 18 Pro, Duo). Availability states: `.available`, `.unavailable(.deviceNotEligible)`, `.unavailable(.modelNotReady)`, other. VERIFIED: https://www.apple.com/apple-intelligence/ ; https://developer.apple.com/tutorials/data/documentation/foundationmodels/generating-content-and-performing-tasks-with-foundation-models.json
- Context window: 4,096 tokens shared across instructions, prompt, tool schemas and output; overflow throws `contextSizeExceeded`; `contextSize` and `tokenCount(for:)` added Feb 2026 (26.4 era). VERIFIED: https://developer.apple.com/tutorials/data/documentation/updates/foundationmodels.md (page found via https://developer.apple.com/documentation/updates/foundationmodels.md) and the generating-content page above. A short passage (a few verses) plus instructions fits comfortably; a whole chapter does not.
- Guided generation: `@Generable` structured output is supported (any schema representable as JSON; unsatisfiable schema errors). VERIFIED in forum thread 833642. Use it for "3 questions + expected key idea".
- Guardrails: input and output checked; `LanguageModelError.guardrailViolation` and `.refusal`; permissive mode `SystemLanguageModel(guardrails: .permissiveContentTransformations)` works for string output only. Feb 2026 update "reduces the possibility of blocking benign content". Guardrails apply only to supported languages. VERIFIED: https://developer.apple.com/tutorials/data/documentation/foundationmodels/improving-the-safety-of-generative-model-output.json ; https://developer.apple.com/tutorials/data/documentation/foundationmodels/supporting-languages-and-locales-with-foundation-models.json . Forum reports of over-blocking emotional journal text: UNVERIFIED (secondary, not opened).
- Offline: inference is local; docs say "on-device" but do not state "works offline" explicitly. Model download after enabling Apple Intelligence needs a network once (`modelNotReady`). Treat as offline-capable after download: reasonable inference, UNVERIFIED as an explicit statement.
- Concurrency/background: requests are queued; background tasks may be throttled or cancelled (Apple engineer, thread 833642). Run the judge in the foreground after the response is typed.
- Private Cloud Compute model: `PrivateCloudComputeLanguageModel`, iOS 27+, larger context and more reasoning, needs managed entitlement `com.apple.developer.private-cloud-compute` and eligibility. Context size value not on the page. VERIFIED: https://developer.apple.com/tutorials/data/documentation/foundationmodels/privatecloudcomputelanguagemodel.json . Do not use: breaks the "never leaves device" requirement.
- (a) Recall questions: feasible. Validate output (3 questions, each answerable from the passage); regenerate on failure.
- (b) Judging: small 3B-class on-device model (size is UNVERIFIED; from a forum poster's question, not Apple). Expect it to accept fluent but generic answers and sometimes refuse. Use as one signal with a hard-coded fallback; never block the day solely on its verdict.
- Python SDK exists (March 2026) for offline prompt evaluation on Mac: https://github.com/apple/python-apple-fm-sdk (listed on the updates page above).

## Non-AI alternatives (all VERIFIED as APIs; efficacy is design judgement)
- Require quoting at least one distinctive word/phrase from the day's passage (exact token match after normalisation). Defeats "foobar" and yesterday's text unless passage words recur.
- Minimum length (e.g. 6+ words), dictionary-word ratio via NLTagger/language recognizer, reject low-entropy strings. Note: tongues must be exempt from the audio side only; the one-line response is normal text.
- Similarity vs last N responses: `NLEmbedding.sentenceEmbedding(for: .english)` + `distance(between:and:distanceType: .cosine)`; also normalised edit distance for near-copies. NLEmbedding is not thread-safe per instance. Language coverage must be checked at runtime (not listed on page). https://developer.apple.com/tutorials/data/documentation/naturallanguage/nlembedding.json
- NLContextualEmbedding (iOS 17+) needs asset download via `requestAssets`, gives per-token vectors (mean-pool yourself); Apple's page points to NLEmbedding for similarity. https://developer.apple.com/tutorials/data/documentation/naturallanguage/nlcontextualembedding.json

## 4. Privacy matrix
| Component | Leaves device? | Notes |
|---|---|---|
| AVAudioEngine tap, own VAD | No | Your code; you control storage |
| SoundAnalysis | No (documented as Core ML classification) | Local model, no network needed; "no network" not stated explicitly, UNVERIFIED |
| SFSpeechRecognizer, `requiresOnDeviceRecognition = true` | No, if recogniser `supportsOnDeviceRecognition`. Otherwise it may use Apple servers | VERIFIED, URL in table row D |
| SpeechAnalyzer/SpeechTranscriber/SpeechDetector | Models are downloaded assets (AssetInventory); processing described as on-device. Explicit "audio never leaves device" statement not found on the page: UNVERIFIED | Consider avoiding since it is not needed |
| SystemLanguageModel (on-device) | No | Apple describes it as the on-device model |
| PrivateCloudComputeLanguageModel | Yes, to Apple PCC | Avoid |
| NLEmbedding / NLContextualEmbedding | No (assets downloaded once) | |
| Prayer text stored | Only if you store it | Use SwiftData/Core Data with Data Protection class complete; store hashes/embeddings instead of text if he prefers |

## Recommendation
- Audio: build A+B. AVAudioEngine tap, `.playAndRecord`, `audio` background mode, session started from a foreground tap. Compute per-second flags: classifier speech-family label above threshold OR own energy + pitch-variation test. Pass when >= N of M minutes flagged (suggest 3.5 of 5 min, wide margin for pauses). Discard buffers immediately. Spike first: record him praying in tongues, log top-5 labels/second.
- Anti-playback: do not claim it. Add (1) refuse to start if other audio is playing and pause media at start, (2) require near-field level range (voice near mic), (3) optional later: custom speaker embedding. State the residual cheat (replay of own voice) plainly; for a self-discipline app that is acceptable.
- Text: ask the recall question after reading (before praying), generated on-device by Foundation Models with `@Generable`, fallback to a fixed template ("quote one word from the passage that stood out"). One-line response gate: contains passage token, length floor, cosine distance vs last 14 responses above threshold; Foundation Models "does this engage with the passage?" as advisory only, with fallback if `.unavailable` or guardrail error.
- Skip SpeechTranscriber/SFSpeechRecognizer for audio; skip PCC.
- Required device: iPhone 15 Pro or later for the LLM features; VAD part works on anything.

## Open unknowns (test on his device)
1. Does the SoundAnalysis built-in classifier label glossolalia as speech/singing/chant? Exact label strings (read `knownClassifications`).
2. Does a 15-min locked-screen AVAudioEngine session survive on current iOS 27.x (forum reports a ~50s SIGKILL on 26.5, unresolved)? Does car Bluetooth/CarPlay change routing or interruptions?
3. Does SoundAnalysis keep delivering results with the screen locked (should, since it is fed by the same tap, but unverified)?
4. Is there any speaker-ID/diarisation API in iOS 27? None found; forum thread asks, no answer.
5. SpeechDetector result payload (timestamps?) is undocumented on the page; irrelevant if using B.
6. Foundation Models quality as a judge for one-line devotional responses; guardrail false positives for prayer/emotional content; behaviour change across 26.4 -> 27.0 model.
7. Exact on-device model size and explicit offline statement: not on Apple's pages read.
8. Current latest iOS (27.2 or later?) unconfirmed.
9. Personal install route: signing/expiry details and App Review background-audio policy not fetched.
