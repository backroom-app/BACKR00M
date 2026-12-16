# Hand-off: picture edge (Dec 16, branch claude/r6-chroma-glass-edge)

## Done
- Chroma 1.2.0's compiled library was read (patch kit from chroma.pw/api/patcher/v1.2.0). It puts no glass on or over artwork. Its glass on artwork tiles and cards sits under the picture: clear glass tinted with the picture's colour at 0.35. Findings: docs/CHROMA-ARTWORK-EDGE.md.
- Settings › Debug › Picture edge (81823dbf0) offers six glass rims over every picture, switchable live and saved in settings.json under `amr.debug.pictureEdge`. The code is Backroom/Debug/EdgeGlassPick.swift; GlassRim routes there in Debug only. Release keeps the stock clear 2 pt rim. CLAUDE.md's picture row says the picker is temporary.
- Gate (Linux): 432 of 433 steps pass. tdd-check times out after 900 s (AMR_TDD_START is not set) but passes on this branch's range alone.

## Confirmed by owner
- The target look is Control Center glass laid over the art ("that's how our UI would be, it's just cleaner"), not Chroma's.

## Next
- The owner tries all six on the phone after the next build and names one.
- Then make the picked variant GlassRim's body, delete EdgeGlassPick.swift and its Settings entry, update one-picture.sh and its test to the picked look (prove the test red first), and drop the temporary note from CLAUDE.md.
- Not compiled for iOS yet. Watch the IPA job for SwiftUI `Glass` and `strokeBorder` type errors in EdgeGlassPick.swift.
