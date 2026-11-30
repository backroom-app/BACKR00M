# Toolbar Glass handoff (Nov 30)

Brief: docs/briefs/toolbar-glass.md. Relay: ab-3b.

## Done (committed, not installed; owner to check on phone)
- 44a578b2: Social top bar's search button uses the shared system glass (TopBarButton, no look).
- 5ff778f5: top bar never shows a background. The Settings › General switch "Hide iOS 27 toolbar background" is gone; every screen calls `hidesToolbarBackground()` (ToolbarChrome.swift). It was never removed before; it had only been moved into General.
- b2c18694: Social → Settings swipe: the incoming title is an overlay, so it no longer widens the top-bar title and gets pushed to the screen edge. The cause is read from code, not watched (no simulator, no install).
- 04e7dbce: top-bar pictures (Social, chat) use `TopBarSize.glass`; the Inbox reaction page uses a normal NavigationStack toolbar with the system close button.
- Red proofs for the top-bar gate tests and the album 3-dot color test (9d8d9c78).

## Gate (scripts/top-bar-one-button.sh)
- `look: .plain` only for the lyrics header's three buttons (owner: they stay bare).
- No hand-made glass, `.buttonStyle(.plain)` or `glassEffect` inside a toolbar item.
- No way to show the top-bar background (`toolbarBackgroundVisibility` other than `.hidden`, the old setting names).
- No hand-sized `SocialAvatar` in a toolbar item; no hand-made glass circle around an xmark.

## Open
- tdd-check still flags 54862263 (Social search button test): the Social chat owns it.
- TODO.md lines were sent to the relay (TODO.md was emptied by another chat).
- Not changed on purpose: Search recents pencil/remove (not toolbar), recap close (overlay), fading Library/Stats/Trackers buttons.
