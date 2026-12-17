# Wiring to apply when the units compile together (from P1 and others)

- NowPlayingHost.swift: add `case musicNP = "musicnp"`; NowPlayingHostMount.body: `if host == .musicNP { content.modifier(MusicNPMount(player: player)) } else { (existing MCUI_LIVE branch) }`.
- App/ContentView.swift `setPopupOpen:` closure, before `#if MCUI_LIVE`: `if NowPlayingHost.current == .musicNP { MusicNPSession.shared.setOpen(open); return }`.
- Views/Library/LibraryJump.swift `NowPlayingClose.now()`, before `#if MCUI_LIVE`: `if NowPlayingHost.current == .musicNP { MusicNPSession.shared.setOpen(false) }`.
- Both controllers need a plain `init()`; they read the player from `MusicNPSession.shared.player`.
- swiftlint: Views/MusicNP needs the same exemptions as Views/MCUI (no_timer, raw numbers, colors, comments, etc.; owner OK Dec 16).
- Hooks to set at startup: `MusicNPBackgroundHooks.source`, `MusicNPShuffleRepeatButton*.source`, `MusicNPNowPlayingTransitionsButton.source`, `MusicNPNowPlayingTransportButtonSources.shared`.
- Open/close: Music.app presents NowPlayingViewController as a UISheetPresentationController from TabBarController, with a `_UISheetAnimationController` subclass (reads/palette-transition.md); P1's `.overFullScreen` is a placeholder for P2.
