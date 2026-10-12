#!/usr/bin/env python3
"""Row-wise profile of an iPhone screenshot, to locate horizontal boundaries.

Prints, per row band: mean luminance, std, and horizontal-edge energy
(sum of |dI/dx|), plus 'vEdge' (sum of |dI/dy|) which spikes exactly on
horizontal boundaries such as the glass cutoff line.
"""
import sys
from PIL import Image

path = sys.argv[1]
im = Image.open(path).convert("RGB")
W, H = im.size
px = im.load()

STEP_X = 3          # horizontal sampling stride
lum = []
for y in range(H):
    row = []
    for x in range(0, W, STEP_X):
        r, g, b = px[x, y]
        row.append((r * 299 + g * 587 + b * 114) // 1000)
    lum.append(row)

n = len(lum[0])
print(f"# {path} {W}x{H} samples/row={n}")
print(f"{'y':>5} {'pct':>5} {'mean':>7} {'std':>6} {'hEdge':>7} {'vEdge':>7}")

def stats(y):
    row = lum[y]
    m = sum(row) / n
    var = sum((v - m) ** 2 for v in row) / n
    he = sum(abs(row[i + 1] - row[i]) for i in range(n - 1)) / (n - 1)
    if y == 0 or y == H - 1:
        ve = 0.0
    else:
        up, dn = lum[y - 1], lum[y + 1]
        ve = sum(abs(dn[i] - up[i]) for i in range(n)) / n
    return m, var ** 0.5, he, ve

rows = []
for y in range(H):
    m, s, he, ve = stats(y)
    rows.append((m, s, he, ve))

# Print a coarse overview so the whole frame fits in one look.
print("--- overview (every 20 rows) ---")
for y in range(0, H, 20):
    m, s, he, ve = rows[y]
    print(f"{y:>5} {100.0*y/H:>5.1f} {m:>7.1f} {s:>6.1f} {he:>7.2f} {ve:>7.2f}")

# Horizontal-boundary candidates: strongest vertical-gradient rows.
print("--- top 40 horizontal boundaries by vEdge ---")
cand = sorted(range(1, H - 1), key=lambda y: -rows[y][3])[:40]
for y in sorted(cand):
    m, s, he, ve = rows[y]
    print(f"{y:>5} {100.0*y/H:>5.1f} {m:>7.1f} {s:>6.1f} {he:>7.2f} {ve:>7.2f}")
