# AMR Transition Geometry Map — every layer, every position
Compiled from the actual code paths (LNPopupController.mm, PopupTransition.swift,
NowPlayingView.swift) + device traces (iPhone 13, 390×844pt, builds 15–37).

## Screen reference (points)
- Screen: 390 × 844. Safe-area top: 50. Home-indicator area: 34.
- Dock capsule (bar at rest-closed): x 9, y 705, w 372, h 48 — bar frame is
  (0, 705, 390, 48), inset 9pt per side for the floating margin.
- Bar thumb (art in the bar): ≈ (100, 777, 30, 30) global — right-ish of the
  leading text, vertically centered in the capsule.
- Parked bar (rest-open, F1 patch): (0, 0, 390, 48) — IN VIEW, 0 opacity.
- NP art slot at rest-open: paused (70.3, 138.3, 249.3, 249.3) ·
  playing (24, 92, 342, 342) — the play-zoom scaleEffect expands the rendered
  art around the same center (195.0, 263.0).
- Strip (popupContentView) at rest-open: full screen minus safe top
  (y 50 → 844)… actually (0, 0, 390, 844) with the NP UI's own padding.
- Strip at rest-closed: (0, 753, 390, 0) — zero-height at the bar top.

## Z-ORDER (window level, bottom → top)
1. Root TabView content (Home/Radio/Library/Search).
2. `_ln_bottomBarExtension` + tab bar container.
3. popupContentView (the STRIP) — inserted BELOW the bar
   (UIViewController+LNPopupSupportPrivate.mm:687). Hosts, inside its
   SwiftUI tree: GlassPane (bottom), ChoreographedBackdrop (blur),
   NowPlayingView UI. Its own backing `_effectView` is force-hidden by the
   driver (`normalizeContentViewBackground`).
4. popupBar (LNPopupBar) — capsule, hosts _contentView (glass effect),
   toolbar/title (text), _imageView (art thumb).
5. SharedGlassController container (window level, during flight) —
   UIVisualEffectView(UIGlassEffect) + CAShapeLayer mask; inserted above the
   strip (exchangeSubview to index 1 from top).
6. ArtMorphController.sharedView (window level, during flight) — the
   persistent shared-element art view, topmost.
7. Debug/handoff layers: none (SkipSwipeAnchor lives inside the NP tree).

## OPEN (p: 0 → 1)
- Announce fires at gesture moment (`ln_amrAnnounceTransitionOpening`).
- Morph: sharedView (30×30 @ thumb) → npArtFrame, quad-Bézier control =
  (end.midX, start.midY), linear t (no extra easing), radius
  3.75 → 9.5 (proportional 0.125 and 10/249.33).
- Glass: SharedGlass mask lerps dock-capsule rect → fullscreen rect on BOTH
  axes with GlassMorph.shaped (p^φ open); radius 26.5 → 40.
- Strip: framework moves the bar from (0,705) to (0,0); strip top rides the
  bar's TOP edge (F2 patch) — so the strip's top edge sweeps 753 → 0.
- Bar chrome: alpha 0 for the whole flight (Q6 vanish-immediately).
- Blur: opacity p² (0→25% at halfway, 100% at end), clipped to the SAME
  GlassMorph radius.
- Bar contents: popupBar.contentView.contentView.alpha = 0 past 2% (Q5).

## DISMISS (p: 1 → 0)
- Announce at drag start; commit re-announce keeps the live morph.
- Morph: sharedView npArtFrame → dock thumb frame; same curve, linear t.
- Glass: mask lerps fullscreen → dock capsule (shaped p^(1/φ)); BOTH axes.
- Strip: bar center follows the finger; strip top edge = bar top edge
  (Q6/Q16 hang-from-top). Bar frame height restored on drag start (round 14
  patch) — the zero-height ¼-bar killer.
- Close commit (state Transitioning → BarPresented): strip contracts into
  the capsule footprint BOTH axes (round 15 patch: width − 2×9, height =
  capsule) then hides at completion.
- Bar chrome: appears (alpha 1) at p ≤ 0.75 = ¼ elapsed (Q15), capsule glass
  stripped during flight (Q15 — the pane is the glass), thumb hidden while
  the morph carries (returns at handoff).
- Blur: 100 → 75% first half, 75 → 0% second half (piecewise), same clip.
- End state: strip hidden, bar docked (0,705,390,48), art in thumb.

## THE FRAME SOURCES (who supplies which number)
- npArtFrame: onGeometryChange in NowPlayingView, adopted only at open rest
  (p > 0.97, no transition) after a 0.45s debounce (play-zoom spring).
- Dock thumb frame: barViewProvider → bar.imageView.convert(to: nil),
  captured only at closed rest with lower-half sanity.
- Capsule for glass: bar frame inset 9pt; if parked (midY < half screen),
  substituted with dock geometry (bottom band).
- Progress p: presentation-layer minY of the strip, endpoints self-calibrated
  (closed ≈ 761/713, open 0), display link at .common + .tracking, 120Hz.

## KNOWN MEASURED CONSTANTS
- Bar height 48 (LNPopupBar h≈48 with our metrics); side margin 9;
  capsule radius ≈ 26.5 (= h/2 − ~1.5 inset); fullscreen radius target 40
  (screen-concentric); dock band top y ≈ 705; dock thumb (100, 777, 30, 30).
