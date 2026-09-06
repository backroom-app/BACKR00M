# Now Playing — open issues

> Presentation is now owned by [LNPopupUI](https://github.com/LeoNatan/LNPopupUI) 4.0.1:
> the popup bar replaces the old mini player, open/close transitions are the framework's,
> and the bar pages between songs. The items below concern NowPlayingView's internals
> (transport, bars, marquee) and remain valid.

- [ ] Art doesn't expand on unpause (play/pause toggle is dead)
- [ ] Play/pause button doesn't swap icon (same cause — parent `DragGesture` swallows button taps)
- [ ] UI runs offscreen on the right (full-screen `ZStack` layers overflow; rebuild layout as `VStack` flow)
- [ ] Volume bar must NOT change on play/pause — only when its own bar is tapped
- [ ] Playback + volume bars resize only when tapped (tap target = the bar itself, not full-width strips; taps anywhere on screen currently toggle volume)
- [ ] Speaker icons go full white when volume bar is tapped (0.5 → 1.0)
- [ ] Current/remaining time goes full white when playback bar is tapped
- [ ] Fill (lighter bar) is draggable to scrub, playback + volume
- [ ] Current/remaining time is **semibold**, 12pt (15pt when bar tapped — verify size)
- [ ] Architecture: the only `ZStack` is inside the bars (track + fill). Layout is flow;
      art expands via `scaleEffect` (visual only, layout never shifts)
- [x] Bottom 3 buttons: 57pt bottom padding (pinned, keep)
- [x] Unpause changes ONLY art size + play/pause icon; song block, times, transport,
      volume, bottom row never move (fixed by flow + scaleEffect, keep)
- [x] Bar follows touch (expands on press, shrinks on release — no stuck state)
- [x] Times grow down/outward from top edge; bar-to-times gap constant
- [x] Times opacity follows tap state only (expanded 1.0 / collapsed 0.35),
      never play/pause
