import json
import math
import pathlib
import re
import sys

STEP = 1.2
BAR = 3
REACH = 40.0


def original(outlines, name):
    icon = outlines[name]
    return [([tuple(map(float, p.split(","))) for p in c["points"].split()], c["side"]) for c in icon["contours"]]


def drawn(assets, style, name, sides):
    text = (assets / style / f"{name}.symbolset" / f"{name}.svg").read_text()
    d = re.search(r'<g id="Regular-M"[^>]*><path [^>]*\bd="([^"]+)"', text).group(1)
    out = []
    for part, side in zip(re.findall(r"M([^Z]+)Z", d), sides):
        nums = [float(v) for v in re.findall(r"-?\d+(?:\.\d+)?", part)]
        out.append((list(zip(nums[0::2], nums[1::2])), side))
    return out


def ball(p, n, everyone, skip):
    best = REACH
    for j, q in everyone:
        if j in skip:
            continue
        dx, dy = q[0] - p[0], q[1] - p[1]
        if dx * dx + dy * dy >= 4 * best * best:
            continue
        toward = dx * n[0] + dy * n[1]
        if toward <= 0:
            continue
        best = min(best, (dx * dx + dy * dy) / (2 * toward))
    return 2 * best if best < REACH else None


def profile(contours):
    everyone = [((ci, i), q) for ci, (pts, _) in enumerate(contours) for i, q in enumerate(pts)]
    rows = []
    for ci, (pts, side) in enumerate(contours):
        n = len(pts)
        row = []
        for i in range(n):
            p, q = pts[i - BAR], pts[(i + BAR) % n]
            tx, ty = q[0] - p[0], q[1] - p[1]
            tl = math.hypot(tx, ty) or 1
            o = (-ty / tl * side, tx / tl * side)
            skip = {(ci, (i + k) % n) for k in range(-BAR, BAR + 1)}
            row.append((ball(pts[i], (-o[0], -o[1]), everyone, skip), ball(pts[i], o, everyone, skip)))
        rows.append([(steady(row, i, 0), steady(row, i, 1)) for i in range(n)])
    return rows


def steady(row, i, k):
    n = len(row)
    near = [row[(i + j) % n][k] for j in range(-2, 3)]
    seen = sorted(v for v in near if v is not None)
    return seen[len(seen) // 2] if len(seen) * 2 > len(near) else None


def corners(pts):
    n = len(pts)
    out = []
    for i in range(n):
        p, m, q = pts[i - 2 * BAR], pts[i], pts[(i + 2 * BAR) % n]
        a = math.atan2(m[1] - p[1], m[0] - p[0])
        b = math.atan2(q[1] - m[1], q[0] - m[0])
        out.append(abs((b - a + math.pi) % math.tau - math.pi) > TURN)
    return out


def bend(before, after):
    worst = 0.0
    for (a, _), (b, _) in zip(before, after):
        n = len(a)
        if n < 4 * BAR:
            continue
        sharp = corners(a)
        moved = [(b[i][0] - a[i][0], b[i][1] - a[i][1]) for i in range(n)]
        for i in range(n):
            if sharp[i]:
                continue
            p, m, q = moved[i - BAR], moved[i], moved[(i + BAR) % n]
            c = math.hypot(p[0] - 2 * m[0] + q[0], p[1] - 2 * m[1] + q[1]) / (BAR * STEP) ** 2
            worst = max(worst, c)
    return worst


def jitter(before, after):
    total, count = 0.0, 0
    for (a, _), (b, _) in zip(before, after):
        for p, q in zip(a, b):
            total += math.dist(p, q)
            count += 1
    return total / max(count, 1)


def report(outlines, assets, style, name):
    before = original(outlines, name)
    after = drawn(assets, style, name, [s for _, s in before])
    if [len(p) for p, _ in before] != [len(p) for p, _ in after]:
        return {"error": "point counts differ from the outline"}
    was, now = profile(before), profile(after)
    gap, weight, lumps = math.inf, math.inf, 0.0
    for (pts, _), wrow, nrow in zip(before, was, now):
        steps = []
        sharp = corners(pts)
        for k, ((w0, g0), (w1, g1)) in enumerate(zip(wrow, nrow)):
            if g0 is not None and g1 is not None and not sharp[k]:
                gap = min(gap, g1 - min(GAP, g0))
            if w0 is not None and w1 is not None and not sharp[k]:
                weight = min(weight, w1 - min(WEIGHT, w0))
                steps.append(w1 - w0 if w0 < LINE else None)
            else:
                steps.append(None)
        n = len(steps)
        for i in range(n):
            a, b = steps[i], steps[(i + 2 * BAR) % n]
            if a is not None and b is not None:
                lumps = max(lumps, abs(a - b))
    return {"gap": gap, "weight": weight, "lumps": lumps, "bend": bend(before, after), "jitter": jitter(before, after)}


GAP = 6.0
WEIGHT = 7.0
LINE = 12.0
TURN = math.radians(25)


def main():
    outlines = json.loads(pathlib.Path(sys.argv[1]).read_text())
    assets = pathlib.Path(sys.argv[2])
    names = sys.argv[3].split(",")
    limits = dict(gap=-0.5, weight=-0.5, lumps=1.5, bend=0.12, jitter=0.35)
    fail = 0
    for style in ("HandDrawnB", "HandDrawnA"):
        for name in names:
            r = report(outlines, assets, style, name)
            if "error" in r:
                print(f"{style}/{name}: {r['error']}")
                fail = 1
                continue
            bad = []
            if r["gap"] < limits["gap"]:
                bad.append(f"neighboring strokes come {GAP + r['gap']:.1f} apart (at least {GAP:.0f}, or SF's own gap)")
            if r["weight"] < limits["weight"]:
                bad.append(f"a line gets {WEIGHT + r['weight']:.1f} thin (at least {WEIGHT:.0f}, or SF's own weight)")
            if r["lumps"] > limits["lumps"]:
                bad.append(f"a line's weight changes by {r['lumps']:.1f} within {2 * BAR * STEP:.0f} units (at most {limits['lumps']})")
            if r["bend"] > limits["bend"]:
                bad.append(f"the wobble bends {r['bend']:.3f} per unit (at most {limits['bend']}): lumps show when drawn big")
            if r["jitter"] < limits["jitter"]:
                bad.append(f"the jitter is only {r['jitter']:.2f} units (at least {limits['jitter']}): no longer hand-drawn")
            line = " ".join(f"{k} {v:.2f}" for k, v in r.items())
            print(f"{'FAIL' if bad else 'ok  '} {style}/{name}: {line}")
            for b in bad:
                print("     " + b)
            fail |= bool(bad)
    sys.exit(fail)


main()
