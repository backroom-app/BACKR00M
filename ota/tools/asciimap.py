#!/usr/bin/env python3
"""Downsample an image to a text map so its layout can be read without vision.

Usage: asciimap.py <image> [cols] [rows]
Prints: (a) a luminance ramp map, (b) a 24-bit colour block map.
"""
import sys
from PIL import Image

path = sys.argv[1]
COLS = int(sys.argv[2]) if len(sys.argv) > 2 else 64
ROWS = int(sys.argv[3]) if len(sys.argv) > 3 else 100

im = Image.open(path).convert("RGB")
W, H = im.size
small = im.resize((COLS, ROWS), Image.BOX)
px = small.load()

RAMP = " .:-=+*#%@"

print(f"# {path} {W}x{H} -> {COLS}x{ROWS}")
print("--- luminance map ---")
for y in range(ROWS):
    line = []
    for x in range(COLS):
        r, g, b = px[x, y]
        v = (r * 299 + g * 587 + b * 114) // 1000
        line.append(RAMP[min(v * len(RAMP) // 256, len(RAMP) - 1)])
    print(f"{y:>3} {''.join(line)}")

print("--- colour map (ANSI 24-bit, two columns per cell) ---")
for y in range(ROWS):
    out = []
    for x in range(COLS):
        r, g, b = px[x, y]
        out.append(f"\x1b[48;2;{r};{g};{b}m  ")
    print(f"{y:>3} {''.join(out)}\x1b[0m")
