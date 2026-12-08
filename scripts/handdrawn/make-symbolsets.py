#!/usr/bin/env python3
import json
import math
import pathlib
import random
import sys

import numpy
import pymupdf
from skimage import measure

STYLES = {
    "HandDrawnA": dict(seed=7, layers=[(1.1, 60.0), (0.65, 15.0), (0.38, 3.0)], grow=-0.05, grow_amp=0.45),
    "HandDrawnB": dict(seed=11, layers=[(1.7, 55.0), (0.9, 18.0), (0.22, 5.0)], grow=1.0, grow_amp=0.85),
}
SCALE = 8
STEP = 1.2
LEFT = 1400.0
NOT_ICONS = {"2h", "a", "left"}


def waves(rng, wave):
    out = []
    for _ in range(3):
        a = rng.uniform(0, math.tau)
        out.append((math.cos(a), math.sin(a), wave * rng.uniform(0.7, 1.3), rng.uniform(0, math.tau)))
    return out


def noise(ws, x, y):
    return sum(math.sin(math.tau * (x * c + y * s) / w + p) for c, s, w, p in ws) / math.sqrt(len(ws))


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
        pts = [((col - 2) / SCALE, (row - 2) / SCALE + 0) for row, col in c]
        if abs(area(pts)) < 0.4:
            continue
        contours.append((resample(pts), toward_white(ink, c)))
    top = clip.y0
    return [([(x, y + top - baseline) for x, y in pts], side) for pts, side in contours], page.rect.width - left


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


def hand(pts, side, style, fields):
    *layers, growf = fields
    n = len(pts)
    out = []
    for i, (x, y) in enumerate(pts):
        px, py = pts[i - 1]
        qx, qy = pts[(i + 1) % n]
        tx, ty = qx - px, qy - py
        tl = math.hypot(tx, ty) or 1
        nx, ny = -ty / tl, tx / tl
        g = side * (style["grow"] + style["grow_amp"] * noise(growf, x, y))
        dx = sum(amp * noise(wx, x, y) for (amp, _), (wx, _) in zip(style["layers"], layers)) + nx * g
        dy = sum(amp * noise(wy, x, y) for (amp, _), (_, wy) in zip(style["layers"], layers)) + ny * g
        out.append((x + dx, y + dy))
    return out


def svg(contours, width, style, name):
    rng = random.Random(f"{style['seed']}:{name}")
    fields = [(waves(rng, w), waves(rng, w)) for _, w in style["layers"]] + [waves(rng, 40.0)]
    d = []
    for pts, side in contours:
        moved = hand(pts, side, style, fields)
        d.append("M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in moved) + "Z")
    guides = "".join(
        f'<line id="{name}" style="fill:none;stroke:#27AAE1;stroke-width:0.5" x1="263" x2="3036" y1="{y}" y2="{y}"/>'
        for name, y in (("Baseline-S", 696), ("Capline-S", 625.541), ("Baseline-M", 1126),
                        ("Capline-M", 1055.54), ("Baseline-L", 1556), ("Capline-L", 1485.54)))
    margins = "".join(
        f'<line id="{name}" style="fill:none;stroke:#00AEEF;stroke-width:0.5" x1="{x:.2f}" x2="{x:.2f}" y1="1030" y2="1150"/>'
        for name, x in (("left-margin-Regular-M", LEFT), ("right-margin-Regular-M", LEFT + width)))
    notes = ('<g id="Notes"><rect height="2200" id="artboard" style="fill:white;opacity:1" width="3300" x="0" y="0"/>'
             '<text id="template-version" style="stroke:none;fill:black;font-family:sans-serif;font-size:13;text-anchor:end;" '
             'transform="matrix(1 0 0 1 3036 1933)">Template v.3.0</text></g>\n')
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">\n'
            '<svg version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="3300" height="2200">\n'
            '<!--glyph: "", point size: 100.0, font version: "", template writer version: "16"-->\n'
            + notes +
            f'<g id="Guides">{guides}{margins}</g>\n'
            f'<g id="Symbols"><g id="Regular-M" transform="matrix(1 0 0 1 {LEFT} 1126)"><path class="monochrome-0 hierarchical-0:primary" fill-rule="evenodd" d="{"".join(d)}"/></g></g>\n'
            '</svg>\n')


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def main():
    pdfs = sorted(p for p in pathlib.Path(sys.argv[1]).glob("*.pdf") if p.stem not in NOT_ICONS)
    assets = pathlib.Path(sys.argv[2])
    traced = {pdf.stem: trace(pdf) for pdf in pdfs}
    for folder, style in STYLES.items():
        root = assets / folder
        root.mkdir(parents=True, exist_ok=True)
        write_json(root / "Contents.json", {"info": {"author": "xcode", "version": 1}, "properties": {"provides-namespace": True}})
        for name, (contours, width) in traced.items():
            if not contours:
                print("no outline:", name)
                continue
            box = root / f"{name}.symbolset"
            box.mkdir(exist_ok=True)
            (box / f"{name}.svg").write_text(svg(contours, width, style, name))
            write_json(box / "Contents.json", {"info": {"author": "xcode", "version": 1},
                                               "symbols": [{"filename": f"{name}.svg", "idiom": "universal"}]})
        print(folder, len(list(root.glob("*.symbolset"))))


main()
