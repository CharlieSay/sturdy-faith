# 10: Install on the phone with the Screen Time permission set up

**What to build:** The app installs on Charlie's own iPhone from his Mac, signed with his paid developer team. It carries the Screen Time capability and the three Screen Time extensions, all sharing one App Group. On first launch Charlie approves Screen Time access with Face ID and the app confirms it is authorised. This ticket proves the permissions work before any blocking is built.

**Blocked by:** None (waits only on paid developer account approval, which is outside the ticket list)

**Status:** ready-for-agent

- [ ] The app is signed with Charlie's team and installs and launches on the phone (device).
- [ ] The Family Controls capability is enabled on the app and on each of the three extensions: activity monitor, shield configuration and shield action (device).
- [ ] The app and the three extensions share one App Group, and a value written by the app is readable by an extension (device).
- [ ] The individual Family Controls authorisation prompt appears and Face ID approval succeeds, and the app shows the authorised status (device).
- [ ] Denying or later revoking access shows a plain "protection is off" state in the app (device).
- [ ] The result of each check is recorded as device-verified, simulator-only or untested.
