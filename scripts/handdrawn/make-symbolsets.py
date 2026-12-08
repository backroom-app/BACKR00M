#!/usr/bin/env python3
import json
import math
import pathlib
import random
import sys

import pymupdf

STYLES = {
    "HandDrawnA": dict(seed=7, amp=0.75, wave=22.0, jitter=0.22, jitter_wave=3.6, grow=0.0, grow_amp=0.0),
    "HandDrawnB": dict(seed=11, amp=1.5, wave=30.0, jitter=0.12, jitter_wave=6.0, grow=0.85, grow_amp=0.45),
}
STEP = 1.4
LEFT = 1400.0


def waves(rng, count, wave):
    out = []
    for _ in range(count):
        a = rng.uniform(0, math.tau)
        out.append((math.cos(a), math.sin(a), wave * rng.uniform(0.7, 1.3), rng.uniform(0, math.tau)))
    return out


def noise(ws, x, y):
    return sum(math.sin(math.tau * (x * c + y * s) / w + p) for c, s, w, p in ws) / math.sqrt(len(ws))


def cubic(p0, p1, p2, p3):
    length = math.dist(p0, p1) + math.dist(p1, p2) + math.dist(p2, p3)
    n = max(2, int(length / STEP))
    pts = []
    for i in range(1, n + 1):
        t = i / n
        u = 1 - t
        pts.append((
            u**3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t**3 * p3[0],
            u**3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t**3 * p3[1],
        ))
    return pts


def line(p0, p1):
    n = max(1, int(math.dist(p0, p1) / STEP))
    return [(p0[0] + (p1[0] - p0[0]) * i / n, p0[1] + (p1[1] - p0[1]) * i / n) for i in range(1, n + 1)]


def contours(drawing):
    out, cur, last = [], [], None
    for item in drawing["items"]:
        kind = item[0]
        if kind == "re":
            r = item[1]
            corners = [(r.x0, r.y0), (r.x1, r.y0), (r.x1, r.y1), (r.x0, r.y1), (r.x0, r.y0)]
            if cur:
                out.append(cur)
            pts = [corners[0]]
            for a, b in zip(corners, corners[1:]):
                pts += line(a, b)
            out.append(pts)
            cur, last = [], None
            continue
        if kind == "qu":
            q = item[1]
            corners = [tuple(q.ul), tuple(q.ur), tuple(q.lr), tuple(q.ll), tuple(q.ul)]
            if cur:
                out.append(cur)
            pts = [corners[0]]
            for a, b in zip(corners, corners[1:]):
                pts += line(a, b)
            out.append(pts)
            cur, last = [], None
            continue
        start = tuple(item[1])
        if last is None or math.dist(start, last) > 0.01:
            if cur:
                out.append(cur)
            cur = [start]
        if kind == "l":
            end = tuple(item[2])
            cur += line(start, end)
        elif kind == "c":
            end = tuple(item[4])
            cur += cubic(start, tuple(item[2]), tuple(item[3]), end)
        last = end
    if cur:
        out.append(cur)
    return [c for c in out if len(c) > 2]


def area(pts):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1])) / 2


def hand(pts, style, fields):
    lowx, lowy, jitx, jity, growf = fields
    n = len(pts)
    closed = math.dist(pts[0], pts[-1]) < 0.05
    if closed:
        pts = pts[:-1]
        n -= 1
    out = []
    for i, (x, y) in enumerate(pts):
        px, py = pts[i - 1]
        nx_, ny_ = pts[(i + 1) % n]
        tx, ty = nx_ - px, ny_ - py
        tl = math.hypot(tx, ty) or 1
        nx, ny = ty / tl, -tx / tl
        g = style["grow"] + style["grow_amp"] * noise(growf, x, y)
        dx = style["amp"] * noise(lowx, x, y) + style["jitter"] * noise(jitx, x, y) + nx * g
        dy = style["amp"] * noise(lowy, x, y) + style["jitter"] * noise(jity, x, y) + ny * g
        out.append((x + dx, y + dy))
    return out


def symbol(pdf):
    page = pymupdf.open(pdf)[0]
    baseline, left = None, None
    for block in page.get_text("rawdict")["blocks"]:
        for ln in block.get("lines", []):
            for span in ln["spans"]:
                for ch in span["chars"]:
                    if ch["c"] == "H":
                        baseline, left = ch["origin"][1], ch["bbox"][2]
    drawings = [d for d in page.get_drawings() if d.get("fill") is not None]
    if baseline is None:
        h = min(drawings, key=lambda d: d["rect"].x0)
        drawings.remove(h)
        baseline, left = h["rect"].y1, h["rect"].x1 + (h["rect"].x0 - page.rect.x0)
    shapes = []
    for d in drawings:
        if d["rect"].x1 <= left + 0.01:
            continue
        shapes.append((contours(d), d.get("even_odd", False)))
    return shapes, baseline, left, page.rect.width


def svg(shapes, baseline, left, width, style):
    rng = random.Random(style["seed"])
    fields = (waves(rng, 3, style["wave"]), waves(rng, 3, style["wave"]),
              waves(rng, 3, style["jitter_wave"]), waves(rng, 3, style["jitter_wave"]),
              waves(rng, 3, style["wave"] * 0.8))
    paths = []
    for cs, even_odd in shapes:
        d = []
        for c in cs:
            pts = hand([(x - left, y - baseline) for x, y in c], style, fields)
            d.append("M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + "Z")
        rule = ' fill-rule="evenodd"' if even_odd else ""
        paths.append(f'<path{rule} d="{"".join(d)}"/>')
    right = LEFT + (width - left)
    guides = "".join(
        f'<line id="{name}" style="fill:none;stroke:#27AAE1;stroke-width:0.5" x1="263" x2="3036" y1="{y}" y2="{y}"/>'
        for name, y in (("Baseline-S", 696), ("Capline-S", 625.541), ("Baseline-M", 1126),
                        ("Capline-M", 1055.54), ("Baseline-L", 1556), ("Capline-L", 1485.54)))
    margins = "".join(
        f'<line id="{name}" style="fill:none;stroke:#00AEEF;stroke-width:0.5" x1="{x:.2f}" x2="{x:.2f}" y1="1030" y2="1150"/>'
        for name, x in (("left-margin-Regular-M", LEFT), ("right-margin-Regular-M", right)))
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">\n'
            '<svg version="1.1" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="3300" height="2200">\n'
            f'<g id="Guides">{guides}{margins}</g>\n'
            f'<g id="Symbols"><g id="Regular-M" transform="matrix(1 0 0 1 {LEFT} 1126)">{"".join(paths)}</g></g>\n'
            '</svg>\n')


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def main():
    pdfs = sorted(pathlib.Path(sys.argv[1]).glob("*.pdf"))
    assets = pathlib.Path(sys.argv[2])
    for folder, style in STYLES.items():
        root = assets / folder
        root.mkdir(parents=True, exist_ok=True)
        write_json(root / "Contents.json", {"info": {"author": "xcode", "version": 1}, "properties": {"provides-namespace": True}})
        for pdf in pdfs:
            shapes, baseline, left, width = symbol(pdf)
            if not shapes:
                print("no outline:", pdf.stem)
                continue
            name = pdf.stem
            box = root / f"{name}.symbolset"
            box.mkdir(exist_ok=True)
            (box / f"{name}.svg").write_text(svg(shapes, baseline, left, width, style))
            write_json(box / "Contents.json", {"info": {"author": "xcode", "version": 1},
                                               "symbols": [{"filename": f"{name}.svg", "idiom": "universal"}]})
        print(folder, len(list(root.glob("*.symbolset"))))


main()
