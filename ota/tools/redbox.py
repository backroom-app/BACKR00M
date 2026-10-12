#!/usr/bin/env python3
"""Locate (a) the big red album-art block and (b) where vertical stretching stops.

The dismissal's backdrop blur renders an extremely stretched copy of the
source, so the box's bottom edge is where that stretch signature ends. The
signature used here: rows inside a region that was scaled up vertically are
nearly identical to their neighbours several pixels away, so the mean
absolute difference at a LAG of N rows drops sharply and stays down.
"""
import sys
from PIL import Image

path = sys.argv[1]
im = Image.open(path).convert("RGB")
W, H = im.size
px = im.load()

def lum(x, y):
    r, g, b = px[x, y]
    return (r * 299 + g * 587 + b * 114) // 1000

print("# A. red block detection (r > 1.35*g, r > 1.35*b, r > 70)")
red_rows = []
for y in range(0, H, 2):
    n = 0
    L = R = -1
    for x in range(0, W, 4):
        r, g, b = px[x, y]
        if r > 70 and r > 1.35 * g and r > 1.35 * b:
            n += 1
            if L < 0:
                L = x
            R = x
    if n > 8:
        red_rows.append((y, L * 1, R, n))
if red_rows:
    print(f"  first red row y={red_rows[0][0]}  last red row y={red_rows[-1][0]}")
    for y, L, R, n in red_rows[::max(1, len(red_rows)//14)]:
        print(f"  y={y:>5} L={L:>4} R={R:>4} redSamples={n}")
else:
    print("  none")

print("# B. vertical-stretch signature, lag=16 rows (mean |I(y+16)-I(y)|)")
print(f"{'y':>5} {'pct':>5} {'d16':>7} {'d4':>7} {'lum':>6}")
STEP = 4
X0, X1 = int(W * 0.10), int(W * 0.90)
for y in range(1280, H - 20, 8):
    s16 = s4 = 0
    n = 0
    lm = 0
    for x in range(X0, X1, 6):
        a = lum(x, y)
        s16 += abs(lum(x, y + 16) - a)
        s4 += abs(lum(x, y + 4) - a)
        lm += a
        n += 1
    print(f"{y:>5} {100.0*y/H:>5.1f} {s16/n:>7.2f} {s4/n:>7.2f} {lm//n:>6}")
