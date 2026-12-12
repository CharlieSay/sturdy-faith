# iOS enforcement feasibility: Screen Time API, single-user, own device
Researched 2026-12-10. VERIFIED = read on a primary source this session. UNVERIFIED = forum anecdote, third-party claim or inference. UNKNOWN = nothing found.
Limits of this research: several developer.apple.com/forums pages returned HTTP 429 (Safari thread 726226, revocation thread 820796). Their content here comes from search snippets, so it is UNVERIFIED. I did not confirm the current iOS version; I assume iOS 26 or 27 and could not verify it. No Apple doc I read lists a 2025-2026 API change for these frameworks (the WWDC25 updates page has none).

## Summary (10 lines)
1. Feasible with native code: authorise (.individual) -> shield apps/domains via ManagedSettings -> main app clears the shield on completion -> DeviceActivity re-applies it at ~4am. Every step maps to a documented API.
2. `.individual` needs no parent or Family Sharing. It asks for Face ID, Touch ID or passcode once. The user can revoke it in Settings, and Apple's docs say deletion restrictions do not apply. Nothing stops him undoing it, so this is self-discipline friction, not a lock.
3. Shields work on apps, app categories, web domains and web-domain categories, all via opaque tokens from `FamilyActivityPicker`. There is no in-app granularity (no Reels without DMs). I found no such API.
4. "Shield all of Safari" is UNVERIFIED. I found no documented way to shield the Safari app itself. Plan on web-domain/category shields, and have the spike test whether Safari appears in the picker.
5. Schedule minimum is 15 min (forum, UNVERIFIED as Apple text). A daily 4am schedule is fine. The 10-15 min wait override fits the minimum, but the "N min unlock" must re-shield through a second schedule.
6. Biggest risk is DeviceActivityMonitor reliability. Dropped or delayed callbacks are widely reported. Mitigate by reconciling shield state from the main app on every launch, and treating the extension as best effort.
7. Entitlement: a free Personal Team is rejected ("Personal development teams do not support the Family Controls (Development) capability", forum, Oct 2026). A paid membership plus Xcode auto-signing is the documented dev path. A distribution request is needed only for TestFlight/App Store/Ad Hoc. Whether a paid account is enough on its own for dev on your own phone is not stated outright by Apple (UNVERIFIED), but the docs say dev access comes "through the Apple Developer Program".
8. Stack: SwiftUI native is the lowest-risk path. Expo with `react-native-device-activity` is viable only through a dev client or prebuild. It has 183 stars, latest release v0.6.1 (2026-02-19), last push 2026-03-09. Expo Go cannot test any of this.
9. Partial blocking for WhatsApp/Slack: only whole-app shields, with a time-window or "unblock until tomorrow" policy. Per-chat or per-workspace blocking is not possible.
10. Smallest spike: ~1-2 days on a real iPhone, native Swift, one target app plus Safari-domain, a 15-min repeating schedule, with explicit pass/fail criteria below.

## Feasibility table
| Capability | Status | Source | Caveat |
|---|---|---|---|
| `requestAuthorization(for: .individual)` on own device | VERIFIED | https://developer.apple.com/documentation/familycontrols/authorizationcenter.md ; https://developer.apple.com/documentation/familycontrols/familycontrolsmember.md | iOS 16+. Needs the Family Controls capability. First call shows an alert, then Face ID/Touch ID. Later calls are silent. |
| Individual auth: needs no parent/Family Sharing | VERIFIED | https://developer.apple.com/videos/play/wwdc2022/110336/ | Usable by any number of apps per device. |
| Revoke via Settings | VERIFIED | WWDC22 110336 (two switches: Screen Time > Apps with Screen Time Access, and the app's own "Screen Time Restrictions" switch) | Whether the Screen Time passcode is required is unresolved. Apple's forum reply asks to file Feedback if no passcode is requested (thread 860738). |
| Revoke by deleting app | VERIFIED (permitted) | AuthorizationCenter doc + WWDC22: restrictions that prevent deleting the app or signing out of iCloud do not apply to individual auth | Whether shields persist after deletion is UNKNOWN. Test in the spike. |
| App notified of revocation | UNVERIFIED / likely poor | https://developer.apple.com/documentation/familycontrols/authorizationcenter.md says status "may change due to external events" and exposes `authorizationStatus` plus a Combine publisher | Forum reports (thread 820796, via snippet) say the publisher does not fire while backgrounded. The library README says external changes register only on restart. Plan: check `authorizationStatus` at every foreground. |
| Shield apps (`shield.applications`) | VERIFIED | https://developer.apple.com/documentation/managedsettings/shieldsettings.md | Tokens only. Names are hidden from the host app by design. |
| Shield app categories / web domains / web-domain categories | VERIFIED | same page | Tokens come from `FamilyActivityPicker`. |
| Shield whole Safari app | UNKNOWN | no doc found; forum thread 726226 unreadable (429) | Do not promise it. Use web domains/categories. Third-party browsers are separate apps and need their own tokens. |
| Token/domain limits | PARTLY VERIFIED | WWDC22: up to 50 named `ManagedSettingsStore`s per process. Forum thread 733361 (snippet): assigning >50 apps or webDomains silently shields none. | Apple text is reported as 50 (some posts say 49). Stay under ~45 total per store. A list of 9 apps plus some domains is far below the limit. |
| Block inside an app (Reels but not DMs) | UNKNOWN (no API found) | `ShieldSettings` exposes only apps, domains and categories | Treat as NO. Confirmed only by absence in the docs. |
| Main app lifts shield on completion | VERIFIED (mechanism) | Named stores are shared between app and extensions (WWDC22). `clearAllSettings()` and setting `shield.*` to nil are in the docs | Main app writes `store.shield.applications = nil`. No extension needed. |
| Re-shield daily at ~4am | VERIFIED API, UNVERIFIED reliability | https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor.md ; DeviceActivitySchedule doc (`repeats`, DateComponents) | Apply the shield in `intervalDidStart`. Apple's own doc example shields in `intervalDidStart`. |
| Schedule minimum 15 min, max 1 week | UNVERIFIED as Apple text | https://developer.apple.com/forums/thread/783153 (developer reply); `MonitoringError.intervalTooShort` is cited there | Fine for a daily 4am schedule. |
| `startMonitoring` overwrite semantics | VERIFIED | https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter/startmonitoring(_:during:events:).md | Re-monitoring overwrites. "Too many or too tightly scheduled activities" throws. iOS 18 beta report says call `stopMonitoring` first (thread 758309, UNVERIFIED). |
| Time zone change | VERIFIED (partial) | same doc: the zone at `nextInterval.start` is used for an interval's events | Behaviour of the schedule itself after a zone change: UNKNOWN. Reconcile on launch. |
| Reboot / offline / low power | UNKNOWN | Reports of extension not firing, delays of minutes to hours, restart as a reset step (threads 745035, 751597, via snippets); README troubleshooting mentions Low Power Mode | No Apple guarantee found. Apple says nothing about SLA. Offline should be irrelevant (all local). |
| Extension reliability generally | UNVERIFIED, many reports | threads 757722, 774285, 736682; a 2026 blog claims unchanged in the iOS 27 beta (low-quality source) | Design for missed callbacks. |
| ShieldAction responses | VERIFIED | https://developer.apple.com/documentation/managedsettings/shieldactionresponse.md : `close`, `defer`, `none`, `openParentalControlsApp` | `openParentalControlsApp` opens "your parental controls app", so it can deep-link him to the practice. Its behaviour for individual auth is UNVERIFIED; test it. |
| Shield screen content | VERIFIED | https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource.md | Extension is sandboxed (no network), must return fast. Custom title/subtitle/icon/button labels are in `ShieldConfiguration`. Values must come from the app group. |
| Extension starts a timer | NO (VERIFIED by report) | thread 783153: `DispatchQueue` delays fail because the system terminates the extension | Use DeviceActivity schedules. |
| Extension calls `startMonitoring` | UNKNOWN | the library README implies actions run in the extension, but not specifically scheduling | Test. Fallback: ShieldAction records the request and returns `openParentalControlsApp`, and the main app schedules. |
| Dev entitlement on own device, paid account | LIKELY | https://developer.apple.com/documentation/xcode/configuring-family-controls.md ("access the entitlement through the Apple Developer Program during development") | Not stated as "no approval needed". Free Personal Team: rejected (forum 852204, unanswered). |
| Distribution entitlement | VERIFIED | same doc: needed for TestFlight/App Store; "supports provisioning profiles for development, Ad Hoc, and App Store distribution"; request also for each extension | Not needed for Xcode installs. See "Open unknowns" on his use case (no TestFlight). |
| Extensions needing the capability | VERIFIED | same doc: Device Activity Monitor, Shield Action, Shield Configuration (and Report) each need it on the App ID | Four bundle IDs to provision (app plus 3 extensions). |

## Answers by question
1. FamilyControls `.individual`: allows managing your own device through Managed Settings and Device Activity. Requires the capability, iOS 16+ and biometric/passcode confirmation. Revocation: two Settings switches (Screen Time list and per-app), or the app calls `revokeAuthorization`. Deleting the app is allowed. The app is NOT reliably notified. Detect by polling `authorizationStatus` in the foreground. Treat "unauthorised" as "all friction gone".
2. Shields: apps, categories and domains as listed above. Safari as a whole is unconfirmed. In-app features cannot be blocked.
3. Lift and re-apply: the app clears its named store when the practice completes. A repeating `DeviceActivitySchedule` (start 04:00) with `intervalDidStart` re-applies the shield. Add a reconciliation step in the app and in `intervalDidStart`: compute "did he complete since the last 4am boundary?" from app-group state, then set the shield accordingly. The extension is a convenience, not the source of truth.
4. Override: see the stack and spike sections. Design below.
5. Entitlements: see table.
6. Stack: see below.
7. Failure modes: see below.

## Override design (wait 15 min, then unlock for N min)
- Shield button (`ShieldConfiguration`): primary "Do today's practice" (ShieldAction returns `openParentalControlsApp`), secondary "Unlock in 15 min".
- On secondary: ShieldAction writes `overrideRequestedAt` into the app group. It tries `startMonitoring("override-wait", start = now+1min, end = now+16..30min)`. If extensions cannot schedule, fall back to a local notification plus opening the app, which schedules.
- `intervalDidStart` for "override-wait" runs at the START of the interval, not the end, so a 15-min wait needs a schedule that starts ~15 min after the request. Use the pattern in forum thread 783153: start at the re-apply/unlock time, end later than 15 min after that. So the interval start is in the future (now+15 min), which is allowed, and the interval length must be >= 15 min.
- In that `intervalDidStart`: clear the store (unlock). Also start "override-relock" with start = now+N and end = start+15 min or more; its `intervalDidStart` re-shields. Effective minimum unlock length is not constrained by the 15-min rule (only the interval length is), but timing precision is UNVERIFIED. Expect minutes of slop.
- Alternative to avoid delay math: `warningTime` on the schedule gives `intervalWillEndWarning` callbacks at finer granularity (Apple doc on DeviceActivitySchedule; a forum recommendation, thread 747557, via snippet). Use one 15-min schedule with a 1-minute warning.
- Weakness: the wait is not enforceable. He can open the app and bypass it by revoking auth. That is by design for a self-authorised user.

## Stack recommendation
| Option | Pros | Cons |
|---|---|---|
| SwiftUI native (recommended) | Direct API access. Three extension targets are plain Xcode templates, and Xcode enables the capability automatically (config doc). No bridge bugs. Easier to debug extensions. Small app: practice screen plus settings. | Needs Swift. The practice UI (passage, prayer, text field) is trivial in SwiftUI. |
| Expo + `react-native-device-activity` (kingstinct, MIT) | Reuses JS skills. Config plugin generates ActivityMonitor, ShieldAction and ShieldConfiguration targets (README). `configureActions` can block/unblock on interval callbacks; has `startMonitoring`, `updateShield`, web-content filter. | Needs a dev client or prebuild. Expo Go cannot prove anything: custom native extensions and the entitlement are impossible there (Expo says only dev builds support custom native modules: https://docs.expo.dev/workflow/expo-go/). README flags: picker view crashes, auth status lag, events work only while the app is alive, the 20-monitor cap, unreliable event reporting. README notes that until the entitlement is approved for every bundle ID, Expo Dev Client builds are not possible, only local Xcode builds. Single maintainer (one org), 19 open issues, no release since Feb 2026. I did not verify it supports the override design. |
| Other npm libs (`expo-app-blocker`, forks) | exist | Not assessed. UNVERIFIED quality. |

Recommendation: write the enforcement layer natively in Swift (app group, shared store, 3 extensions, ~300 lines). If the rest of the product is already Expo/React Native, keep the UI in RN only after the native spike passes, then either wrap the Swift code as an Expo module or adopt the library once the spike has shown which behaviours you need. Never start from Expo Go.

## Spike plan (real device, ~1-2 days)
Setup: paid Apple Developer account, iPhone on current iOS, Xcode. Native SwiftUI app plus Monitor, ShieldAction and ShieldConfiguration extensions, sharing an App Group. Build to the device from Xcode. No TestFlight.

Steps and acceptance criteria:
1. Authorise. Call `requestAuthorization(for: .individual)`. PASS: status is `.approved`, and a Face ID/passcode prompt appears once. Record whether the Screen Time passcode is needed to revoke.
2. Pick and persist. Show `FamilyActivityPicker`, store the selection in the app group. PASS: select Instagram, WhatsApp and a web domain, and see the tokens survive a relaunch. Also record whether Safari appears as a selectable app and whether any category blocks it.
3. Shield. `store.shield.applications = tokens` and `webDomains`. PASS: icons dim, launching shows the custom `ShieldConfiguration`, and the domain is blocked in Safari.
4. Release on completion. A "Complete practice" button sets the store nil. PASS: the apps open immediately, without relaunch of the main app.
5. Re-shield. Register a repeating schedule: start now+16 min, end +1 hour, `repeats: true`. In `intervalDidStart` re-apply the shield and write a timestamp to the app group. PASS: the shield is back within ~2 min of the start, with the main app killed.
6. Real 4am run. Set a schedule 04:00-23:59, complete the practice at ~22:00, sleep. PASS: next morning the shield is back at 04:00 +/- a few minutes with no manual launch. Run it 3 nights, once with the phone rebooted during the day, once on Low Power Mode, and once with a time-zone change.
7. Override. ShieldAction secondary button writes a request and starts the wait schedule. PASS: the shield lifts 15 +/- 3 min later and relocks after N min, with the app killed. Log whether the extension may call `startMonitoring`.
8. Failure probes. Revoke in Settings and watch the shield and `authorizationStatus`. Delete the app and watch what happens to shields. Record both.
Pass criteria for the product: steps 1-6 pass on 3 consecutive nights, with fallback reconciliation on launch demonstrably correcting any missed callback. If step 6 fails, the product still works with the main-app reconciliation (shield re-applied the first time he opens the app or via a local notification), but not enforcement while the app is closed.

## Failure modes and bypasses
- Revoke auth in Settings, or delete the app: allowed for individual auth (WWDC22). No re-lock.
- Other browsers or web apps: the shield covers selected tokens only. Any unselected browser, or sites loaded through an unshielded app, bypass it. Unlisted apps (e.g. another social app) are free.
- Screen Time passcode: the doc and forum say the passcode protects Screen Time settings. A trusted friend could set it, but that adds a third party, which he excluded.
- Missed extension callbacks (many forum reports). The reconcile-on-launch logic is the fix. A local notification at 04:05 asking him to open the app is a cheap nudge, and opening the app re-applies the shield.
- Silent over-limit: more than ~50 tokens in one store shields nothing (thread 733361). Keep the list small.
- Picker crashes (README of the RN library).
- `startMonitoring` errors (`intervalTooShort`, too many activities). Always log and surface errors; the forum case in thread 783153 failed silently because the error was only printed.
- Time/timezone manipulation: he can change the date. Not tested. UNKNOWN.
- WhatsApp/Slack: only whole-app. Suggested policy: leave them in a separate named store that is shielded only in his chosen windows (e.g. 04:00 to practice complete), or exclude them entirely.

## Open unknowns (to settle in the spike or with Apple)
- Can Safari itself be shielded, or only domains/categories?
- Does a shield persist after revocation or app deletion?
- Does the Screen Time passcode gate the two revoke switches for `.individual`?
- Can ShieldAction call `startMonitoring`? Does `openParentalControlsApp` work for individual auth?
- Real-world 4am reliability on the current iOS, across reboots, Low Power Mode and time zone changes. No Apple SLA exists.
- Whether schedules survive reboot, and whether a schedule crossing midnight (04:00 to 03:59) is accepted. Use two intervals in the spike if not.
- Whether a paid account alone suffices for the development entitlement on his own phone, with no Apple request. Apple's doc is ambiguous; confirm when enrolling. Related: the Apple doc describes the distribution request as "to distribute your app", so a personal build via Xcode should not need it. UNVERIFIED for a build that expires (a paid-account dev profile lasts 1 year).
- Current iOS version and any iOS 26/27 changes to Screen Time APIs: not verified. I found no Apple doc change, but I could not read the iOS 26/27 release notes.

## Key sources
- https://developer.apple.com/documentation/familycontrols/authorizationcenter.md
- https://developer.apple.com/documentation/familycontrols/familycontrolsmember.md
- https://developer.apple.com/documentation/xcode/configuring-family-controls.md
- https://developer.apple.com/documentation/managedsettings/shieldsettings.md
- https://developer.apple.com/documentation/managedsettings/shieldactionresponse.md
- https://developer.apple.com/documentation/managedsettingsui/shieldconfigurationdatasource.md
- https://developer.apple.com/documentation/deviceactivity/deviceactivitymonitor.md
- https://developer.apple.com/documentation/deviceactivity/deviceactivityschedule.md
- https://developer.apple.com/documentation/deviceactivity/deviceactivitycenter/startmonitoring(_:during:events:).md
- https://developer.apple.com/videos/play/wwdc2022/110336/
- https://developer.apple.com/forums/thread/783153 , /860738 , /852204 , /733361 , /747557 , /757722 , /774285
- https://github.com/kingstinct/react-native-device-activity (API: pushed 2026-03-09, v0.6.1 2026-02-19)
- https://docs.expo.dev/workflow/expo-go/
