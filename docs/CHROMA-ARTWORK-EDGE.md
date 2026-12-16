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

## Second pass: glass next to or over artwork (Dec 16)

Every function that builds glass (UIGlassEffect, UIGlassContainerEffect, a `UIVisualEffectView`, Chroma's glass helpers at 0x18f5a4, 0x18f660 and 0x18f904) and also touches an image (a `UIImageView`, `image`, `setImage:`, cover or artwork):

| Address | Class or place | Glass and the image |
|---|---|---|
| 0x256f00, 0x25774c | Home shortcut tile (`SGRTileSurface`, `SGRTilePlate`, "home tile") | Behind the tile: a gradient plate, then a `UIVisualEffectView` with `UIGlassEffect effectWithStyle:1` (clear), tinted with the cover's colour at alpha 0.35, iOS 26 and later only. The cover thumbnail sits on top, clipped (`masksToBounds`), continuous corner 9 at scale. No glass over the cover. |
| 0x4e7f9c | Search category card (`SGRSearchCardPlate`) | The same stack: a gradient plate (zPosition -2), then a clear `UIGlassEffect` tinted with the card's colour at 0.35 (zPosition -1). The card's picture and label stay above both. |
| 0x6d0d28 | `SGLockPlatter` (only in `SGLockScreenPreviewView`, the lock-screen preview in Settings) | A glass platter with corner 30. The 44 pt artwork in it has corner 8 (continuous), `clipsToBounds`, and `borderWidth` 0.5 in white at alpha 0.14. That is a drawn hairline, not glass. |
| 0x22bb74, 0x213de4, 0x4005c0, 0x18c3b0, 0x409e1c | Artist preview card, artist hero, player showcase, bare cover view | `UIBlurEffect` backdrops behind portraits and covers, not glass. |
| 0x3dfbdc | Screenshot copier | Copies each existing glass view into a snapshot, along with its corner configuration. It adds no glass of its own. |
| 0x14d6ac, 0x16baf4, 0x380144, 0x3a1868, 0x7e191c | Onboarding, search bar, bar editor, tab-bar preview, shader debug | Glass on controls; the image is a button symbol. |

So Chroma's glass and artwork share a frame only where the glass is the card or tile the picture sits on (clear glass tinted with the picture's colour at 0.35). No glass sits over a picture or its edge. The one edge on a picture is a 0.5 pt white hairline at alpha 0.14, and only in the lock-screen preview.
