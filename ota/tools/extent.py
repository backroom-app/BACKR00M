#!/usr/bin/env python3
"""Per-row horizontal extent of non-black content.

A capsule (the music bar) shows up as a band whose leftmost/rightmost
non-black columns are INSET with rounded, progressively changing ends. A
full-bleed blurred sheet shows up as full width (0..W).
"""
import sys
from PIL import Image

path = sys.argv[1]
y0 = int(sys.argv[2])
y1 = int(sys.argv[3])
THRESH = int(sys.argv[4]) if len(sys.argv) > 4 else 12

im = Image.open(path).convert("RGB")
W, H = im.size
small = im.crop((0, y0, W, y1)).resize((W, y1 - y0), Image.BOX)
px = small.load()
h = y1 - y0

print(f"# {path} W={W} ROI {y0}..{y1} thresh={THRESH}")
print(f"{'absY':>5} {'L':>5} {'R':>5} {'span':>5} {'fill%':>6} {'meanLum':>8}")
prev = None
for y in range(h):
    L = R = -1
    s = 0
    n = 0
    for x in range(W):
        r, g, b = px[x, y]
        v = (r * 299 + g * 587 + b * 114) // 1000
        s += v
        n += 1
        if v > THRESH:
            if L < 0:
                L = x
            R = x
    mean = s // n
    if L < 0:
        # black row: only report when it is a change
        if prev is not None:
            print(f"{y0+y:>5} {'--':>5} {'--':>5} {'0':>5} {'0.0':>6} {mean:>8}")
            prev = None
        continue
    span = R - L + 1
    if prev is None or abs(span - prev) > 6 or y % 10 == 0:
        print(f"{y0+y:>5} {L:>5} {R:>5} {span:>5} {100.0*span/W:>6.1f} {mean:>8}")
    prev = span
