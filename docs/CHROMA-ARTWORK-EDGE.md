# How Chroma draws the edge of artwork (read from its compiled code, Dec 16)

Owner, Dec 16: "The glass edge for like every image still doesn't match Chroma ... download the Chroma source and then literally copy it exactly."

## Where the code came from

- Chroma has no public source. Its site (spoti.pw, which redirects to chroma.pw) patches the user's Spotify IPA in the browser. The patch kit is served at `https://chroma.pw/api/patcher/v1.2.0`, a zip of 15,111,282 bytes (sha256 `0a23651e…f2aa1d`), "Chroma 1.2.0 for Spotify 9.2.4".
- The kit holds `files/Frameworks/spotifyglass.dylib`: arm64 Mach-O, mostly Objective-C, 15,251,296 bytes (sha256 `73dfc87e…b1974d9c`).
- How it was read: llvm-objdump for the disassembly, plus a small Python reader for the parts llvm-objdump can't follow (chained fixups, the class and method lists, the selector stubs, the class refs, the GOT). Each `objc_msgSend` call then shows its selector, and each class load shows its class. Nothing was copied into the app.

## What Chroma does to artwork

No path that shows a cover, thumbnail, artist photo or profile picture adds glass, a border, a rim or a shadow to it.

- Thumbnails and covers are only clipped. The thumbnail-holder pass (function at 0x27ed30, gated by the setting `spotifyglass.redesign.flatThumbs`) checks that the holder holds exactly one picture view, then sets `layer.masksToBounds = YES` on the holder and its picture views. It reads the existing `cornerRadius` and adds nothing on top.
- Moving covers copy the still cover's mask (`-[SGRMotionThumbView followMask:of:]`): same `CAShapeLayer` path and fill rule. No glass, no border.
- Library cards (`Components.UI.CardLibrary.Artwork`, `Artwork.Row.Library`, function 0x2e56c0, `SGRLibraryCardCover`) place a plain `CALayer` with a background colour behind the card. They add no edge on the picture.
- Every UIKit glass call in the binary (`UIGlassEffect effectWithStyle:`, `UIGlassContainerEffect`, `setCornerConfiguration:`) sits on controls and surfaces: the search bar (`-[SGSearchRoot buildBar]`), glow buttons, card sheets, the lens (`SGRLens`, with an extra 1 pt white `borderWidth` and a black shadow of radius 8 and offset 0,4), the bar editor, sing controls, the restart pill, the font plate, the preview tint, and the shader debug views.
- Every SwiftUI glass call (`glassEffect(_:in:)` with `Glass.clear` / `.regular`, `.tint`, `.interactive`, at 0x50a28, 0x50f84, 0x56fdc, 0xb0c48, 0xb22c8, 0xb55e0 and 0xc1168) is in a `Capsule`: buttons and pills.
- The layer borders in the binary (`setBorderWidth:`) are on tip highlight rings (4 pt, corner 18, continuous), accent swatches, social friend chips, preview cards and similar. None is on a cover.
- The setting keys carry no artwork edge, rim or glass option. The glass keys are `glass.style`, `glass.tint` and `glass.touch`, which all apply to controls.

## So

The "glass edge" the owner sees on Chroma's artwork is not drawn by Chroma's code. Either Spotify 9.2.4's own artwork view (Encore `ImageView`) draws it, or it is the system glass of the controls lying over the art. Spotify's binary is not in the kit (the user supplies a decrypted IPA), so this could not be checked here. Backroom's `GlassRim` (the stock `.clear` glass masked to a 2 pt ring) has no matching call in Chroma to copy.
