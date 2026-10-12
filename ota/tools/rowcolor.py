#!/usr/bin/env python3
"""Colour + boundary report for the dismissal screenshot.

Reports, per sampled row: mean RGB of three horizontal thirds, plus a
full-width horizontal-edge score and the mean colour above/below the
strongest boundary candidates. Locates the glass / no-glass cutoff.
"""
import sys
from PIL import Image

path = sys.argv[1]
y0 = int(sys.argv[2])
y1 = int(sys.argv[3])
im = Image.open(path).convert("RGB")
W, H = im.size
px = im.load()

def band(x0, x1, y):
    r = g = b = 0
    n = 0
    for x in range(x0, x1, 4):
        pr, pg, pb = px[x, y]
        r += pr; g += pg; b += pb; n += 1
    return (r // n, g // n, b // n)

# 1. colour thirds
print(f"# {path} {W}x{H} ROI y {y0}..{y1}")
print(f"{'y':>5} {'rowmean':>16} {'left3':>16} {'mid3':>16} {'right3':>16}")
for y in range(y0, y1, 6):
    lm = band(0, W // 3, y)
    mm = band(W // 3, 2 * W // 3, y)
    rm = band(2 * W // 3, W, y)
    allv = tuple((lm[i] * W // 3 + mm[i] * W // 3 + rm[i] * W // 3) // (W // 3 * 3) for i in range(3))
    print(f"{y:>5} {str(allv):>16} {str(lm):>16} {str(mm):>16} {str(rm):>16}")

# 2. full-width horizontal edges: use only the middle 60% of the width so
# content edges at the sides do not dominate.
x0, x1 = int(W * 0.20), int(W * 0.80)
print("--- strongest full-width horizontal boundaries ---")
scores = []
for y in range(y0 + 1, y1 - 1):
    s = 0
    for x in range(x0, x1, 4):
        a = sum(px[x, y - 1]) / 3
        c = sum(px[x, y + 1]) / 3
        s += abs(c - a)
    scores.append((s / ((x1 - x0) / 4), y))
for sc, y in sorted(scores, reverse=True)[:25]:
    above = band(0, W, y - 3)
    below = band(0, W, y + 3)
    print(f"y={y:>5} score={sc:>7.2f} above={above} below={below}")
