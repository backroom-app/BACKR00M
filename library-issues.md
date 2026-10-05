# Library Tab + Album View — Issues Log

Date: Sep 6, 2026. Source of truth = `~/Downloads/Untitled.zip` (Figma traces over
real iOS 26.1 Apple Music screenshots, 1170×2532 = 390×844 pt @3x). Pixels
referenced below were sampled from the PNGs embedded in those SVGs (same files
as `IMG_2442/IMG_2444/IMG_2445.PNG`).

## Open issues (from the report)

All eight below are fixed in code (each item records how); what remains is the
on-device verification under TODO.

1. **Toolbar "Library" title should always be in the toolbar when at top of screen.**
   Kept the system large title (`navigationBarTitleDisplayMode(.large)`) pinned at
   the top; it is never replaced by a custom header.
2. **3-dot toolbar button should not have a circle.**
   Fixed — the trailing button was literally `ellipsis.circle`; now a bare
   `ellipsis` glyph (plain button style, white).
3. **Toolbar disappears when the user scrolls down (iOS 26 Apple Music style).**
   The real API, `toolbarMinimizeBehavior(.onScrollDown)`, ships in iOS 27 and is
   absent from the installed 26.x SDK, so the behavior is reproduced from the
   scroll offset: bar hides after scrolling ~90pt, returns on any upward scroll /
   drag back to top. `.tabBarMinimizeBehavior(.onScrollDown)` (iOS 26) is already
   used for the tab bar.
4. **Lazy grid album name / artist name don't match the trace.**
   Measured the real screenshot: under each tile the album title is **13pt**
   (caption ink 28px cap height — the previous 17pt was far too big), artist line
   is 13pt regular in **#828287** (real pixel 130,130,135). Fonts/colors fixed;
   captions were also missing on tiles 3–4 (artist omitted), now every tile shows
   both lines. Duplicate-album tiles are kept intentionally (real Music bug).
5. **5-item list text is not centered.**
   Labels sat in a 12.67pt top-aligned frame inside the row, so the glyphs hung
   low. Labels are now full-height (44pt) boxes like the icons → both glyphs sit
   on the row's vertical center line.
6. **Divider color still wrong.**
   Ground truth: every row separator in the real screenshots (Library list AND
   album song list) samples **(42,42,43) = #2A2A2B**. `Palette.separator` was
   #2A2A2C (a trace overlay guess) → set to #2A2A2B. Also killed the remaining
   place a *system* (default-light) separator could leak through and the extra
   divider under the last Library row (real app has none there).
7. **Song-list track numbers should be #808080.**
   Numbers inherited the row's white; added `Palette.trackNumber` #808080.
8. **Album art: default = trace size; only expands when over-pulling at the top;
   must not stay expanded after the bounce-back.**
   The old math used `-contentOffset`, but at rest contentOffset is already
   negative (content inset), so the art sat permanently at its max expanded size.
   Now: rest = exactly 254pt (trace), expansion only for pull-beyond-top, spring
   back to 1 on release (no lingering full-size during/after bounce).

## TODO

- [x] Measure divider pixel color from the actual screenshots → #2A2A2B
- [x] Measure grid caption ink → title 13pt semibold white, artist 13pt #828287
- [x] Plain ellipsis toolbar button (no `.circle` glyph)
- [x] Minimize nav bar on scroll down (emulated iOS 26 behavior)
- [x] Center 5-row labels vertically
- [x] Remove divider under the last Library row
- [x] Track numbers #808080
- [x] Fix album-art overscroll baseline (no permanent full-size expansion)
- [x] Hide system separators wherever they could still appear (Disc header)
- [ ] Device check: title pinned at top + hides on scroll-down feel — needs the
      latest build
- [ ] Device check: grid caption size/leading against trace — needs the latest
      build
- [ ] Device check: album art pull-to-expand + bounce-back — needs the latest
      build
- [ ] Consider `toolbarMinimizeBehavior(.onScrollDown)` once SDK ≥ 27

## Later fixes (2026-10-04)

- **Album track sort.** Unnumbered tracks no longer interleave by title among
  the numbered ones in the album song list.
- **Track numbers no longer wrap.** 2+ digit numbers (10, 11, …) stay on one
  line — the number label now uses a `minWidth` frame.
- **Now Playing volume bar no longer shifts layout.** It lives in a fixed
  expanded-width slot, so it no longer reflows the surrounding controls.
