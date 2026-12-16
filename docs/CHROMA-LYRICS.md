# Chroma's lyrics screen, from its compiled code (Dec 16)

Source: Chroma 1.2.0's `spotifyglass.dylib` (from chroma.pw's patch kit; how it was read is in docs/CHROMA-ARTWORK-EDGE.md). The lyrics screen is `SGRKaraokeView`, which holds one `SGRKaraokeLineView` per line, one `SGRKaraokeWordView` per word, an `SGRKaraokeBreakView` for the gap between verses, and an `SGRKaraokeLayout` per line. Its look is an `SGRLyricsStyle` (JSON) plus the user's Lyrics Look sliders.

How sure each value is:
- **Read**: the number is in the code or in the built-in style JSON.
- **Partly read**: the call is certain, but some of its numbers could not be decoded (the library hides some constants and strings behind its own decryption).
- **Not found**: the code was not reached in this pass.

## Values

| Item | Chroma | How sure |
|---|---|---|
| Font, current line | `SGRLyricsStyle.fontOfSize:secondary:`: `UIFont.systemFont(ofSize:weight:)`, or the rounded / serif / mono design (`fontDescriptorWithDesign:`), or a named font. The style's weight is on a 100 to 900 scale (default style: none given). Size: `takeScale` = round(30 × textScale × size slider) | Read |
| Font, other lines | The same font and size; other lines are scaled with a transform instead (below) | Read |
| Second line (translation, romanized) | Its own font at round(24 × textScale × ...), from `fontOfSize:secondary:YES`; colour `translation` in the style. Ruby (furigana) has its own frames and offsets in the layout (`rubyFrames`, `rubyOffsets`) | Read (24); the factor is partly read |
| Alignment | Style `layout.align`: `center` or `start`. `layout.anchor` puts the current line that far down the view (0.32 to 0.72 in the built-ins). `linesBefore` / `linesAfter` limit how many lines show around it | Read |
| Default look | `{"format": 1, "id": "default", "name": "Default", "motion": {}}`, so every motion setting is at its slider default | Read |
| Slider defaults (percent of base) | glow 100, wave 100, blur 100, smoothness 100, glowSpread 100, edge 100, lift 100, dim 30, otherScale 97, fade 0, cascade 100, spacing 100, backingScale 62 (Lyrics Look settings, `spotifyglass.redesign.lyricsLook.*`) | Read |
| Other lines dimmed | `dim` 30 by default. The line's alpha is set from it, and Neon uses 25, Subtitles 45 | Read (setting); the exact alpha curve is not decoded |
| Other lines blurred | A real Core Animation gaussian blur on the line's layer (`filters.gaussianBlur.inputRadius`), animated with a `CABasicAnimation` over 0.6 s with a timing function. The current line gets blur 0. Blur grows with distance from the current line (blur slider 100) | Read (0.6 s, filter); the radius per line is not decoded |
| Other lines scaled | `CGAffineTransformMakeScale` by otherScale, 97% by default (Poster 90, Subtitles 92); the current line is 1.0 | Read |
| Line change | `placeLine:at:animated:` moves each line's center, transform, alpha and blur. Each line is delayed 0.04 s more than the one before it (cascade 100); other constants in it are 0.3, 0.7, -0.22 and 0.08 | Partly read |
| Current line on | `setActive:`: `UIView.animate(withDuration: 0.3, delay: ..., options: ...)` for the fill, a 0.35 s fade, and a spring `animate(withDuration:delay:usingSpringWithDamping: 0.9, initialSpringVelocity: 0, ...)`; then `settle` on each word | Read (0.3, 0.35, damping 0.9) |
| Word or syllable fill | Yes. `SGRKaraokeWordView` does `fillTo:` (the sweep across a word), `glowAt:`, `waveAt:` (the word rises and falls), `floatAt:` and `markUnder:`. The style's `sung.fill` is `word` (Poster), `sweep` (Neon, Highlighter, Novel), `line` (Subtitles) or, in the default, the slider look. Words carry `riseStart` / `riseEnd` | Read (names and modes); the motion curves are not decoded |
| Glow on the current line | glow 100 and glowSpread 100 by default (Neon 200 and 170, Novel 70 and 140); glow colour from the style (`glow`) | Read (settings); radius not decoded |
| Lift | `lift` 100 by default: the current line rises a little (Novel 60) | Read (setting) |
| Gap between verses | `SGRKaraokeBreakView`: `playFrom:to:`, `showTime:running:at:rate:` and `rest`, sized from the line font (`initWithFont:`). It is a timed dots indicator that fills over the gap | Read (structure); look not decoded |
| Background | The lyrics have no plate of their own; `backingScale` 62 and `backingAlpha` set a backing behind the text when one is used. The player's own backdrop sits behind | Partly read |
| Scroll | Its own clock (`tick`, display link through `startLink`), not a UIScrollView spring. Scrolling by hand (`handScrolling`) pauses following until `followSong` | Read |

## Backroom today (Backroom/Views/Lyrics/LyricsPane.swift)

| Item | Backroom | Difference from Chroma |
|---|---|---|
| Font | `.system(size: 30, weight: .bold)` (`Design.Lyrics.lyricsLineFontSize`) | Same 30 pt base. Chroma has no fixed weight in its default (the style sets it, 600 to 900 in the built-ins) and scales the size with textScale and the size slider |
| Other lines | `.white.opacity(0.42)`, same size | Chroma scales other lines to 97%, blurs them with a real gaussian blur that grows with distance, and dims them by its dim setting (30). Backroom has no scale and no blur |
| Word fill | Words turn from 0.42 to 1 opacity as they are sung, `.easeInOut(0.28)` per word | Chroma sweeps a fill across each word (`fillTo:`), with glow, wave and lift on the sung word |
| Line change | `.easeInOut(duration: 0.22)` on the active flag; the list scrolls to the line | Chroma: a 0.3 s change plus a 0.9-damping spring, each line delayed 0.04 s after the one before (a cascade), blur animated over 0.6 s |
| Alignment | `.leading` (`.trailing` for the backdrop singer); the side inset is 33 | Chroma: center or start from the style, and the current line held at `anchor` (a share of the view's height) |
| Translation | `.system(size: 15ish subheadline, weight: .medium)`, 0.75 opacity when active, 0.4 when not | Chroma: its own font at 24 / 30 of the line size, in the style's translation colour |
| Glow and lift | None | Chroma: glow and a small lift on the current line |
| Verse gap | None found in LyricsPane | Chroma: a timed break indicator (`SGRKaraokeBreakView`) |
| Edges | `ListFadeMask` fades the list's top and bottom | Chroma: the `edge` and `fade` settings (fade 0 by default) |

## Not decoded yet

The exact alpha for each distance, the blur radius per line, the glow radius, the lift distance, the break indicator's look and the per-word fill curves. These sit in functions whose constants pass through the library's own decryption. The next pass would trace `SGRKaraokeView.placeLine:at:animated:`, `SGRKaraokeWordView.fillTo:` / `glowAt:` and `SGRKaraokeBreakView.playFrom:to:` with the register values followed by hand.
