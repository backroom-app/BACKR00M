# Handoff 2026-11-28: music bar collapse + remote install

This chat is the main chat (owner, Nov 28 evening).

## Open now
1. Music bar no longer shrinks on scroll in Stats, Library and Settings (other tabs fine).
   Cause: those tabs keep neighbour pages built in a ZStack, so the tab has several scroll views and iOS tracks none.
   Fix written (committed with this handoff, NOT yet compiled or tried on the phone):
   `tabBarFollowsShownPage(page)` in AppleMusicReplica/Views/SwipePager.swift picks the scroll view that covers the most screen and calls `setContentScrollView(_:for: .bottom)` on the owning controller and its navigation controller. Used by SwipePager and RadioView (Stats).
   Next: run scripts/app-typecheck.sh, build, owner checks the bar shrinks on Stats, Library, Settings. If it doesn't, check timing (tracker picks before pages move) or that the owner controller is the right one.
2. Installing on the phone remotely (owner is away from the Mac, phone only on Tailscale; no cable, no same Wi-Fi):
   - The OTA link (ota/serve.py + tailscale serve, https://macbook-pro.tail03cfa5.ts.net/install.html) does NOT work: the app is signed with the owner's free personal team (profile TimeToLive 7, LocalProvision). iOS downloaded it but never installed it.
   - devicectl can't find the phone over Tailscale (no Bonjour).
   - Phone answers on Tailscale 100.104.68.126; only open port in 49152-65535 is 63256.
   - Owner: stop using pymobiledevice3 (a scratch script hung connecting). Was about to try making Apple's devicectl see the phone by announcing its _remotepairing._tcp service on the Mac with `dns-sd -P ... 63256 ... 100.104.68.126` (needs the phone's real TXT record: identifier/authTag; unknown). Other ideas: owner suggested sideloading.
   - The phone still runs build 59655bff (3:40 pm). Everything below is waiting for it.

## Done this chat (all committed)
- Library title slides "Library" <-> "Settings" with the swipe (shared SlidingPageTitle / PageTitleSwipe / PageTitleText in SwipePager.swift; gate scripts/one-sliding-title.sh).
- Library page dots (SwipePager `dots: true`).
- Page swipe tap stronger (0.75).
- Settings in Library: Import audio sits above the music bar (`floatingUniversalButton(inTab:)`), no small center title, debug era section and DebugEraStaging.swift removed; PullActions.swift removed.
- Closed the old Search chat (applemusicreplica-18) by killing its process.

## Owner checks once a build is on the phone
1. Library: swipe to Settings, big title slides to "Settings", tap felt, dots show.
2. Settings: Import audio above the music bar; no debug button; no small center title.
3. Stats / Library / Settings: scrolling down shrinks the music bar again.
4. Library pencil: drag the 5 rows.
