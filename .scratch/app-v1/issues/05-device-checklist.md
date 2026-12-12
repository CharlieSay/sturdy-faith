# 05: Prayer step device checklist

Run on the iPhone 18 Pro Max with a **Debug** build (the classifier list only exists in Debug). Record each result as **device-verified**, **simulator-only** or **untested**, with the date and iOS version. Write down labels and numbers only, never what was prayed.

| # | Check | How | Pass when | Result |
|---|-------|-----|-----------|--------|
| 1 | 15-minute locked-screen run in the car | Phone in the mount, connected to the car as usual. Tap Start, lock the screen, pray aloud for 15 min while driving. Unlock. | Timer shows ~15:00 and still says Listening. Voice minutes are roughly the time spent speaking. App wasn't killed (watch for the ~50 s background kill reported on iOS 26.5). | untested |
| 2 | Other audio pauses counting | Start praying, then play a sermon podcast and, separately, music from the phone. | Note: "Other audio is playing. Voice isn't counted until it stops." Voice time stops rising while it plays and resumes after. Also note whether Start paused the podcast (it should) and whether music kept playing (it should). | untested |
| 3 | Interruption resumes | Start praying. Take a phone call; separately, trigger Siri. | During: "Interrupted. Your minutes so far are kept." Afterwards: it resumes on its own, or shows "Tap Resume to carry on" and Resume works. Minutes before the call are kept. Note which happened for a call and for Siri, screen locked and unlocked. | untested |
| 4 | Tongues label check | Pray in tongues for 2 min, phone unlocked, watching the DEBUG list. Repeat in English. | Write down the top labels and typical confidence for each. Lines marked `V` counted as voice. If tongues mostly shows a label not in `VoiceLabels.voice`, add it there. | untested |
| 5 | Low Power Mode | Turn on Low Power Mode, repeat check 1 for 5 min. | Same as check 1. | untested |

## Also note while running these

- Which mic was used in the car (iPhone or car/CarPlay). The session prefers the iPhone mic and keeps the car stereo out of call mode (no Bluetooth HFP). If the car mic would be better, switch to `.allowBluetoothHFP` in `VoiceMeter.categoryOptions` and re-run 1.
- Whether "Not saved yet. It'll keep trying." appears after unlocking. That would mean saves fail while the phone is locked (data protection on the store), and a kill while locked would lose the minutes since the lock.
- The orange mic dot in the status bar matches the app's "Listening" line.
- Whether the voice counted while a car radio (not the phone) plays speech. Expected: it counts, because the app can't tell. Accepted limitation.

## Simulator results (before device)

| Check | Result |
|-------|--------|
| Listening indicator on only while the mic is live | untested (Xcode first-launch setup not finished) |
| Timer passes at 5:00, not 4:59 | Pure logic checked on the Mac in a scratch run; simulator untested |
| Voice counted from the Mac mic | untested |
