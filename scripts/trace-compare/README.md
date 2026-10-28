# Trace-compare: proving our views pixel-identical to Apple Music

Reference shots live OUTSIDE the repo: `~/Downloads/airdrop`
(135 PNG @1170x2532 + 4 MP4 screen recordings). Nothing here copies them.

Home and Stats are OURS — excluded from every comparison by construction
(there is no Apple reference for them, so they can never appear in a pair).

## 1. Inventory: what screens do the traces cover?

```bash
python3 inventory.py ~/Downloads/airdrop ./output
```

Clusters by the top-300px (nav) + bottom-300px (tab bar / music bar)
chrome hash, so same-screen-different-content still groups. Open
`output/contact_sheet.html`, label each shot's screen in the dropdown,
Export → `trace_labels.json`.

## 2. Our captures: match each labeled state on-device

Same phone (iPhone 13), same 1170x2532, same appearance/text-size
settings. Same screen, same scroll position, placeholder content where
Apple shows personal/dynamic content. Name them to pair:
`ours_library_01.png` ↔ trace `IMG_0xxx.PNG`. Keep the pairing list in
`pairs.json`: `{"ref": "...", "ours": "...", "masks": "masks_library.json"}`.

## 3. Diff: zero tolerance on chrome, dynamic regions masked

```bash
python3 diff_pair.py <ref> <ours> masks_library.json ./output/library_01
```

`masks_*.json` per screen: `{"ignore": [[x,y,w,h],...]}` rects over
artwork, titles, lists, progress — everything content-driven — plus
`"ignore_status_bar": true` (clock/signal/battery always differ).
`score.json`: `identical: true` (0 mismatched px on unmasked chrome) or
the mismatch count + `diff.png` with misses in red. Fix the biggest red
region, re-capture, repeat — the UI2Codeⁿ loop with you as judge.

## 4. Videos

The 4 MP4s are animation references, not diff inputs: scrub frame by
frame (QuickTime/ffmpeg), pull durations + easings, match them in code
like the earlier transport/sheet timing work.

## Status

- [ ] Traces labeled (contact sheet → trace_labels.json)
- [ ] Masks authored per screen
- [ ] Our captures taken per pair
- [ ] All pairs `identical: true`
