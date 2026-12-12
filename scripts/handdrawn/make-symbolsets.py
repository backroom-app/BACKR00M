#!/usr/bin/env python3
import json
import math
import pathlib
import random
import sys

STYLES = {
    "HandDrawnB": dict(seed=11, layers=[(1.7, 55.0), (0.9, 18.0), (0.22, 5.0)], grow=1.0),
    "HandDrawnBig": dict(seed=11, layers=[(1.7, 55.0), (0.9, 18.0), (0.22, 5.0)], grow=1.0, calm=0.25,
                         only={"play.fill", "pause.fill", "backward.fill", "forward.fill"}),
}
LEFT = 1400.0
HALF_STROKE = 4.5
MIN_GAP = 6.5
MIN_WEIGHT = 7.0
REACH = 30.0
SMOOTH = 4
ROOM = 4.0
CURVE = 0.04
CELL = 5.0
NEAR = 3
CORNER = 8


def waves(rng, wave):
    out = []
    for _ in range(3):
        a = rng.uniform(0, math.tau)
        out.append((math.cos(a), math.sin(a), wave * rng.uniform(0.7, 1.3), rng.uniform(0, math.tau)))
    return out


def noise(ws, x, y):
    return sum(math.sin(math.tau * (x * c + y * s) / w + p) for c, s, w, p in ws) / math.sqrt(len(ws))


def outlines(icon):
    return [([tuple(map(float, p.split(","))) for p in c["points"].split()], c["side"]) for c in icon["contours"]]


class Points:
    def __init__(self, contours):
        self.grid = {}
        for ci, (pts, _) in enumerate(contours):
            for i, (x, y) in enumerate(pts):
                self.grid.setdefault((math.floor(x / CELL), math.floor(y / CELL)), []).append(((ci, i), (x, y)))

    def ball(self, p, n, skip):
        best, touch = REACH / 2, None
        gx, gy = math.floor(p[0] / CELL), math.floor(p[1] / CELL)
        span = math.ceil(REACH / CELL)
        for cx in range(gx - span, gx + span + 1):
            for cy in range(gy - span, gy + span + 1):
                for key, q in self.grid.get((cx, cy), ()):
                    if key in skip:
                        continue
                    dx, dy = q[0] - p[0], q[1] - p[1]
                    toward = dx * n[0] + dy * n[1]
                    if toward <= 0:
                        continue
                    r = (dx * dx + dy * dy) / (2 * toward)
                    if r < best:
                        best, touch = r, key
        return (2 * best, touch) if touch else (math.inf, None)


def calm(values, k=SMOOTH):
    n = len(values)
    if n < 2 * k + 1:
        low = min(values)
        return [low] * n
    lows = [min(values[(i + j) % n] for j in range(-k, k + 1)) for i in range(n)]
    return [sum(lows[(i + j) % n] for j in range(-k, k + 1)) / (2 * k + 1) for i in range(n)]


def measure(contours):
    points = Points(contours)
    balls = {}
    for ci, (pts, side) in enumerate(contours):
        n = len(pts)
        for i in range(n):
            p, q = pts[i - NEAR], pts[(i + NEAR) % n]
            tx, ty = q[0] - p[0], q[1] - p[1]
            tl = math.hypot(tx, ty) or 1
            o = (-ty / tl * side, tx / tl * side)
            width, across = points.ball(pts[i], (-o[0], -o[1]), {(ci, (i + k) % n) for k in range(-NEAR, NEAR + 1)})
            gap, _ = points.ball(pts[i], o, {(ci, (i + k) % n) for k in range(-CORNER, CORNER + 1)})
            balls[(ci, i)] = (o, width, gap, across)
    out = []
    for ci, (pts, _) in enumerate(contours):
        rows = []
        for i in range(len(pts)):
            o, width, gap, across = balls[(ci, i)]
            far = balls[across][2] if across else math.inf
            rows.append((o, min(width, REACH), gap, far))
        out.append(rows)
    return out


def room(gap):
    return min(max(0.0, (gap - MIN_GAP) / 2), ROOM)


def ease(a, out, back):
    if a >= 0:
        return out * math.tanh(a / out) if out > 0 else 0.0
    if back == math.inf:
        return a
    return -back * math.tanh(-a / back) if back > 0 else 0.0


def hand(pts, rows, style, bends, grain):
    near = calm([room(g) for _, _, g, _ in rows])
    far = calm([room(f) for _, _, _, f in rows])
    reach = sum(amp for amp, _ in bends) or 1.0
    limits = []
    for i in range(len(pts)):
        width = rows[i][1]
        want = max(style["grow"], (MIN_WEIGHT - width) / 2)
        g = min(want, near[i])
        left = near[i] - max(g, 0.0)
        back = far[i] - max(min(want, far[i]), 0.0) + max(0.0, width - 2 * HALF_STROKE)
        limits.append((g, left, back))
    scales = calm([min(1.0, min(left, back) / reach) for _, left, back in limits], 2 * SMOOTH)
    out = []
    for i, (x, y) in enumerate(pts):
        o, width, _, _ = rows[i]
        g, left, back = limits[i]
        depth = min(width / 2, HALF_STROKE)
        cx, cy = x - o[0] * depth, y - o[1] * depth
        dx = scales[i] * sum(amp * noise(fx, cx, cy) for amp, (fx, _) in bends)
        dy = scales[i] * sum(amp * noise(fy, cx, cy) for amp, (_, fy) in bends)
        a = dx * o[0] + dy * o[1]
        across = ease(a, left, back)
        t = ease(sum(amp * noise(fx, x, y) for amp, (fx, _) in grain), max(0.0, left - max(across, 0.0)), math.inf)
        shift = across - a + g + t
        out.append((x + dx + o[0] * shift, y + dy + o[1] * shift))
    return out


def svg(contours, rows, width, style, name):
    rng = random.Random(f"{style['seed']}:{name}")
    calm = style.get("calm", 1.0)
    fields = [(min(amp, CURVE * (wave / math.tau) ** 2) * calm, wave, (waves(rng, wave), waves(rng, wave))) for amp, wave in style["layers"]]
    bends = [(amp, f) for amp, wave, f in fields if wave >= 2 * HALF_STROKE]
    grain = [(amp, f) for amp, wave, f in fields if wave < 2 * HALF_STROKE]
    d = []
    for (pts, _), r in zip(contours, rows):
        moved = hand(pts, r, style, bends, grain)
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
    traced = json.loads(pathlib.Path(sys.argv[1]).read_text())
    assets = pathlib.Path(sys.argv[2])
    only = set(sys.argv[3].split(",")) if len(sys.argv) > 3 else None
    shapes = {}
    for name, icon in traced.items():
        if only and name not in only:
            continue
        contours = outlines(icon)
        if not contours:
            print("no outline:", name)
            continue
        shapes[name] = (contours, measure(contours), icon["width"])
    for folder, style in STYLES.items():
        root = assets / folder
        root.mkdir(parents=True, exist_ok=True)
        write_json(root / "Contents.json", {"info": {"author": "xcode", "version": 1}, "properties": {"provides-namespace": True}})
        for name, (contours, rows, width) in shapes.items():
            if "only" in style and name not in style["only"]:
                continue
            box = root / f"{name}.symbolset"
            box.mkdir(exist_ok=True)
            (box / f"{name}.svg").write_text(svg(contours, rows, width, style, name))
            write_json(box / "Contents.json", {"info": {"author": "xcode", "version": 1},
                                               "symbols": [{"filename": f"{name}.svg", "idiom": "universal"}]})
        print(folder, len(list(root.glob("*.symbolset"))))


if __name__ == "__main__":
    main()
