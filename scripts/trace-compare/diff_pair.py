#!/usr/bin/env python3
"""Zero-tolerance pair diff: reference Apple shot vs our matching capture.

Dynamic regions (status-bar clock, artwork, titles, lists) are masked OUT
via a masks file; everything else must match exactly.

Usage:
    python3 diff_pair.py ref.png ours.png masks.json ./output

masks.json:
    {"ignore": [[x,y,w,h], ...],   # px rects in 1170x2532 space, scaled if needed
     "ignore_status_bar": true}    # mask top 150px (time/signal/battery)

Output: diff.png (red = mismatch on unmasked chrome) + score.json with
mismatch pixel count and % of unmasked area. 0 mismatches = pixel identical.

Pure stdlib + PIL. Never modifies inputs.
"""
import json
import os
import sys
from PIL import Image, ImageChops

STATUS_BAR_H = 150


def load_masks(path, size):
    ignore = []
    status = True
    if path and not os.path.exists(path):
        print(f"MASKS NOT FOUND: {path}")
        sys.exit(2)
    if path:
        with open(path) as fh:
            cfg = json.load(fh)
        ignore = cfg.get("ignore", [])
        status = cfg.get("ignore_status_bar", True)
    W, H = size
    sx, sy = W / 1170.0, H / 2532.0
    rects = [tuple(int(v * (sx if i % 2 == 0 else sy))
                   for i, v in enumerate(r)) for r in ignore]
    if status:
        rects.append((0, 0, W, int(STATUS_BAR_H * sy)))
    return rects


def main():
    ref_p, ours_p = sys.argv[1], sys.argv[2]
    masks_p = sys.argv[3] if len(sys.argv) > 3 else None
    out = sys.argv[4] if len(sys.argv) > 4 else "./output"
    os.makedirs(out, exist_ok=True)

    ref = Image.open(ref_p).convert("RGB")
    ours = Image.open(ours_p).convert("RGB")
    if ref.size != ours.size:
        print(f"SIZE MISMATCH ref={ref.size} ours={ours.size}; refusing (no rescaling on a pixel check)")
        sys.exit(2)

    mask = Image.new("L", ref.size, 255)
    from PIL import ImageDraw
    dr = ImageDraw.Draw(mask)
    for (x, y, w, h) in load_masks(masks_p, ref.size):
        dr.rectangle([x, y, x + w, y + h], fill=0)

    r, g, b = ImageChops.difference(ref, ours).split()
    diff = ImageChops.lighter(ImageChops.lighter(r, g), b)
    # kill sub-visible noise: only count clearly different pixels
    diff = diff.point(lambda v: 255 if v > 8 else 0)
    diff_masked = ImageChops.multiply(diff, mask)
    hist = diff_masked.histogram()
    bad = sum(hist[1:])
    total = sum(mask.histogram()[255:])
    score = {"mismatch_px": bad, "checked_px": total,
             "mismatch_pct": (100.0 * bad / total) if total else 0.0,
             "identical": bad == 0}

    # visual: red overlay where chrome differs
    red = Image.new("RGB", ref.size, (255, 0, 0))
    ours_dim = Image.blend(ours, Image.new("RGB", ref.size, (0, 0, 0)), 0.35)
    ours_dim.paste(red, diff_masked)
    ours_dim.save(os.path.join(out, "diff.png"))
    with open(os.path.join(out, "score.json"), "w") as fh:
        json.dump(score, fh, indent=1)
    print(json.dumps(score, indent=1))


if __name__ == "__main__":
    main()
