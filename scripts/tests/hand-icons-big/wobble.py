import importlib.util
import json
import math
import pathlib
import re
import sys

spec = importlib.util.spec_from_file_location("symbols", pathlib.Path(sys.argv[4]))
symbols = importlib.util.module_from_spec(spec)
spec.loader.exec_module(symbols)
traced = json.loads(pathlib.Path(sys.argv[1]).read_text())
assets = pathlib.Path(sys.argv[2])
names = sys.argv[3].split(",")


def path_points(svg):
    d = re.search(r' d="([^"]+)"', svg).group(1)
    return [tuple(map(float, p.split())) for c in d.split("Z") for p in re.split(r"[ML]", c) if p.strip()]


def wobble(folder, name):
    drawn = path_points((assets / folder / f"{name}.symbolset" / f"{name}.svg").read_text())
    contours = symbols.outlines(traced[name])
    still = dict(symbols.STYLES["HandDrawnB"], calm=0.0)
    flat = path_points(symbols.svg(contours, symbols.measure(contours), traced[name]["width"], still, name))
    return math.sqrt(sum(math.dist(a, b) ** 2 for a, b in zip(drawn, flat)) / len(flat))


failed = False
for name in names:
    if not (assets / "HandDrawnBig" / f"{name}.symbolset").exists():
        print(f"FAIL {name} has no calm copy for big sizes (HandDrawnBig)")
        failed = True
        continue
    plain, calm = wobble("HandDrawnB", name), wobble("HandDrawnBig", name)
    if plain <= 0 or calm > plain * 0.3:
        print(f"FAIL {name} drawn big wobbles {calm:.2f}, the small one {plain:.2f}: big icons wobble about 75% less")
        failed = True
sys.exit(1 if failed else 0)
