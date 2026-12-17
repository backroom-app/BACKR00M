#!/usr/bin/env python3
import json
import math
import pathlib
import sys

import numpy
import pymupdf
from skimage import measure

SCALE = 8
STEP = 1.2
ROOM = 60
NOT_ICONS = {"2h", "a", "left"}


def trace(pdf):
    page = pymupdf.open(pdf)[0]
    baseline, left = None, None
    for block in page.get_text("rawdict")["blocks"]:
        for ln in block.get("lines", []):
            for span in ln["spans"]:
                for ch in span["chars"]:
                    if ch["c"] == "H":
                        baseline, left = ch["origin"][1], ch["bbox"][2]
    clip = pymupdf.Rect(left, 0, page.rect.width, page.rect.height)
    pix = page.get_pixmap(matrix=pymupdf.Matrix(SCALE, SCALE), clip=clip, colorspace=pymupdf.csGRAY)
    ink = 1 - numpy.frombuffer(pix.samples, dtype=numpy.uint8).reshape(pix.height, pix.width) / 255.0
    ink = numpy.pad(ink, 2)
    contours = []
    for c in measure.find_contours(ink, 0.5):
        pts = [((col - 2) / SCALE, (row - 2) / SCALE) for row, col in c]
        if abs(area(pts)) < 0.4:
            continue
        top = clip.y0 - baseline
        pts = [(x, y + top) for x, y in resample(pts)]
        contours.append({"side": toward_white(ink, c), "points": " ".join(f"{x:.2f},{y:.2f}" for x, y in pts)})
    width = page.rect.width - left - ROOM
    xs = [float(p.split(",")[0]) for c in contours for p in c["points"].split()]
    if xs and max(xs) > width - 0.5:
        width = max(xs) + min(xs)
    return {"width": round(width, 3), "contours": contours}


def resample(pts):
    out, carry = [pts[0]], 0.0
    for a, b in zip(pts, pts[1:]):
        seg = math.dist(a, b)
        t = STEP - carry
        while t <= seg:
            out.append((a[0] + (b[0] - a[0]) * t / seg, a[1] + (b[1] - a[1]) * t / seg))
            t += STEP
        carry = seg - (t - STEP)
    if len(out) > 3 and math.dist(out[-1], out[0]) < STEP * 0.5:
        out.pop()
    return out


def toward_white(ink, c):
    votes = 0
    n = len(c)
    for i in range(0, n, max(1, n // 12)):
        r0, c0 = c[i - 1]
        r1, c1 = c[(i + 1) % n]
        tr, tc = r1 - r0, c1 - c0
        tl = math.hypot(tr, tc) or 1
        nr, nc = tc / tl * 2.5, -tr / tl * 2.5
        r, cc = c[i]
        a = sample(ink, r + nr, cc + nc)
        b = sample(ink, r - nr, cc - nc)
        votes += 1 if a < b else -1
    return 1 if votes >= 0 else -1


def sample(ink, r, c):
    r = min(max(int(round(r)), 0), ink.shape[0] - 1)
    c = min(max(int(round(c)), 0), ink.shape[1] - 1)
    return ink[r, c]


def area(pts):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1])) / 2


def main():
    pdfs = sorted(p for p in pathlib.Path(sys.argv[1]).glob("*.pdf") if p.stem not in NOT_ICONS)
    out = pathlib.Path(sys.argv[2])
    traced = json.loads(out.read_text()) if out.exists() else {}
    for pdf in pdfs:
        traced[pdf.stem] = trace(pdf)
    out.write_text(json.dumps(dict(sorted(traced.items())), indent=0, separators=(",", ":")) + "\n")
    print("outlines", len(traced))


main()
