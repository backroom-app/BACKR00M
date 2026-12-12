import json
import math
import pathlib
import re
import sys

traced = json.loads(pathlib.Path(sys.argv[1]).read_text())
assets = pathlib.Path(sys.argv[2])
names = sys.argv[3].split(",")


def path_points(svg):
    d = re.search(r' d="([^"]+)"', svg).group(1)
    return [[tuple(map(float, p.split())) for p in re.split(r"[ML]", c) if p.strip()] for c in d.split("Z") if c.strip()]


def wobble(folder, name):
    svg = (assets / folder / f"{name}.symbolset" / f"{name}.svg").read_text()
    drawn = path_points(svg)
    total, count = 0.0, 0
    for contour, moved in zip(traced[name]["contours"], drawn):
        pts = [tuple(map(float, p.split(","))) for p in contour["points"].split()]
        shifts = [math.dist(a, b) for a, b in zip(pts, moved)]
        mean = sum(shifts) / len(shifts)
        total += sum((s - mean) ** 2 for s in shifts)
        count += len(shifts)
    return math.sqrt(total / count)


failed = False
for name in names:
    big = assets / "HandDrawnBig" / f"{name}.symbolset"
    if not big.exists():
        print(f"FAIL {name} has no calm copy for big sizes (HandDrawnBig)")
        failed = True
        continue
    plain, calm = wobble("HandDrawnB", name), wobble("HandDrawnBig", name)
    if calm > plain * 0.3:
        print(f"FAIL {name} drawn big wobbles {calm:.2f}, the small one {plain:.2f}: big icons wobble about 75% less")
        failed = True
sys.exit(1 if failed else 0)
