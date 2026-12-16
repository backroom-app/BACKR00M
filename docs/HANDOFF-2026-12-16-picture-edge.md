# Hand-off: picture edge (Dec 16, branch claude/r6-chroma-glass-edge)

## Done
- Chroma 1.2.0's compiled library was read (patch kit from chroma.pw/api/patcher/v1.2.0). It puts no glass on or over artwork. Its glass on artwork tiles and cards sits under the picture: clear glass tinted with the picture's colour at 0.35. Findings: docs/CHROMA-ARTWORK-EDGE.md.
- Settings › Debug › Picture edge (81823dbf0) offers six glass rims over every picture, switchable live and saved in settings.json under `amr.debug.pictureEdge`. The code is Backroom/Debug/EdgeGlassPick.swift; GlassRim routes there in Debug only. Release keeps the stock clear 2 pt rim. CLAUDE.md's picture row says the picker is temporary.
- Gate (Linux): 432 of 433 steps pass. tdd-check times out after 900 s (AMR_TDD_START is not set) but passes on this branch's range alone.

- The rim narrows with the picture (937b7ec6d). `Picture.rim` (Core) gives no rim below 24 pt, then one point per 88 pt of side, never past the rim's own width. A 44 pt row thumbnail gets a 0.5 pt hairline. Today's rim (Release too) and every Debug variant use it. The proof is `GlassRimSizeTests`, proven red first, plus two mutation rows; one-picture.sh requires the rule.
- Only real Liquid Glass, shaped by masks (owner). Variant 6 (Control Center rim) was dropped because its light came from a gradient mask; five variants are left. Variants 4 and 5 use a blurred mask band, and the owner may count that as fake too.
- App switcher: there is no public way to keep the glass live. iOS shows a still snapshot taken as the app leaves the screen, and Liquid Glass renders live only on screen.

## Confirmed by owner
- The target look is Control Center glass laid over the art ("that's how our UI would be, it's just cleaner"), not Chroma's.

## Owner's pick (Dec 16, 227ce56ac)
- Option 1, clear glass, with "more white on edges and less of an actual reflection". GlassRim is now `.clear.tint(.white.opacity(Design.Shared.pictureGlassRimWhite))` (0.4), masked to the ring that narrows with the picture. The picker, its Settings section, the DEBUG-CHOICES entry and CLAUDE.md's temporary wording are gone.
- Next: the owner checks the white edge on the phone. If it needs to be whiter or softer, only pictureGlassRimWhite changes.

## Later the same day
- Owner: "glass edge looks perfect on gradients, no refraction or warping" (374b31a08). GlassRim is now a soft white edge, not glass: a white strokeBorder at pictureGlassRimWhite (0.4), Picture.rim wide, blurred by half its width and clipped inside the picture. one-picture.sh refuses glass on the rim. Next: the owner checks it on the phone; tune only pictureGlassRimWhite and pictureGlassRim.
- Lyrics study (c9753a561): docs/CHROMA-LYRICS.md has Chroma 1.2.0's lyrics values and the differences from LyricsPane. Next: a fresh chat ports it after the owner says go. It should also trace the functions the doc lists as not decoded (placeLine:at:animated:, fillTo:, glowAt:, the break view).
- Tools to read Chroma again: download https://chroma.pw/api/patcher/v1.2.0 (needs chroma.pw allowed), unzip files/Frameworks/spotifyglass.dylib, disassemble with llvm-objdump -d, then name selectors and classes with a small chained-fixups reader (described in docs/CHROMA-ARTWORK-EDGE.md).
