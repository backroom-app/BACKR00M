#!/usr/bin/env python3
"""Overlay + measure the artist-page footer against the designer's trace.

The reference is the screenshot embedded in
`~/Downloads/apple music clone/Artist UI (3 screenshots chained together, 1
seperate).svg`. That SVG carries TWO embedded PNGs: the three chained page
screenshots the user aligned into one continuous scroll, and one separate
capture of the page bottom. The footer (Genre facts + Similar Artists rail)
lives in the second, so that is the default `reference.png` (`--which 0`
extracts the chained one instead).

Same engine as the album/search rigs (`scripts/album-snapshots/workflow.py`):
strict same-size comparison, per-region ink/edge scoring, red/blue overlay,
boosted diff. Regions are in the trace's own 1170x2532 pixel space (iPhone 13
@3x), so a region box is a claim about where something is *supposed* to be and
`inkDelta` reports how far off ours is with no scaling to hide a shift.

    python3 scripts/artist-snapshots/compare.py OURS.png
    python3 scripts/artist-snapshots/compare.py --extract
    python3 scripts/artist-snapshots/compare.py --which 0 --extract

A capture is worth nothing unless the app is on the artist page scrolled to
the footer — Genre row and Similar Artists circles visible, same as the trace.
"""
import argparse
import base64
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SVG = Path.home() / 'Downloads/apple music clone/Artist UI (3 screenshots chained together, 1 seperate).svg'

sys.path.insert(0, str(ROOT / 'scripts/album-snapshots'))
import workflow as w  # noqa: E402  (the album rig's engine, reused on purpose)

# Footer regions, measured on the trace's second embedded screenshot (the
# separate bottom capture). Background there is #1c1c1e (28); bounds below
# came from non-background scans: circles are 298px (99pt) diameter starting
# at x=60 (20pt), pitch 334px (111pt, i.e. a 12pt gap); names sit ~11pt under
# the circles at ~15pt; the Genre facts and the section heading share the
# 20pt left margin.
REGIONS = {
    'genre_label': (60, 1455, 400, 1496),    # "Genre" — 12pt grey label
    'genre_value': (60, 1505, 400, 1568),    # "Hip-Hop/Rap" — 16pt white
    'similar_heading': (60, 1698, 560, 1766),
    'circle_1': (60, 1808, 358, 2106),       # 99pt circles, 12pt gap
    'circle_2': (394, 1808, 692, 2106),
    'circle_3': (728, 1808, 1026, 2106),
    'artist_name_1': (60, 2120, 358, 2190),  # ~15pt, centred under circle 1
}


def extract(which=1, out=None):
    """Pull embedded screenshot `which` out of the SVG without opening it."""
    out = Path(out) if out else HERE / 'reference.png'
    svg = SVG.read_text(encoding='utf8', errors='replace')
    images = re.findall(r'data:image/png;base64,([A-Za-z0-9+/=]+)', svg)
    if not images:
        sys.exit(f'no embedded PNG in {SVG}')
    if which >= len(images):
        sys.exit(f'{SVG} carries {len(images)} embedded PNG(s); index {which} is out of range')
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(base64.b64decode(images[which]))
    print(f'extracted image{which} -> {out} {Image.open(out).size}')
    return out


def capture(out, device='booted'):
    """Screenshot the simulator, which must be showing the artist footer."""
    out.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['xcrun', 'simctl', 'io', device, 'screenshot', str(out)], check=True)
    print(f'captured {out} {Image.open(out).size}')
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('ours', nargs='?', help='our artist-footer screenshot (1170x2532)')
    ap.add_argument('--capture', action='store_true', help='screenshot the booted simulator instead')
    ap.add_argument('--device', default='booted', help='simulator udid for --capture')
    ap.add_argument('--reference', default=str(HERE / 'reference.png'))
    ap.add_argument('-o', '--out', default=str(HERE / 'results/current'))
    ap.add_argument('--extract', action='store_true', help='re-extract reference.png from the SVG, then exit')
    ap.add_argument('--which', type=int, default=1, help='embedded image index (1 = the footer capture)')
    args = ap.parse_args()

    if args.extract:
        extract(args.which, out=args.reference)
        return
    if not Path(args.reference).exists():
        extract(args.which, out=args.reference)

    out = Path(args.out)
    ours = (capture(Path(args.ours) if args.ours else out / 'ours.png', args.device)
            if args.capture or not args.ours else Path(args.ours))
    report = w.compare(args.reference, ours, out, regions=REGIONS)

    stamp = hashlib.sha256(ours.read_bytes()).hexdigest()[:8]
    for name in ('overlay', 'diff'):
        src = out / f'{name}.png'
        if src.exists():
            shutil.copyfile(src, out / f'{name}-{stamp}.png')
    report['captureSHA'] = stamp
    w.write_json(out / 'comparison.json', report)
    print(f"\ncapture {ours} sha256:{stamp}")
    print(f"   {out / f'overlay-{stamp}.png'}   <- open this one; the name tracks the capture")
    print(f"   {out / f'diff-{stamp}.png'}")

    worst = sorted(report['regions'].items(), key=lambda kv: -kv[1]['score'])[:5]
    print(f"\noverall score {report['score']:.4f}   (lower is better; 0 would be identical)")
    print("worst regions:")
    for name, r in worst:
        d = r['inkDelta'] or {}
        shift = f"shifted {d.get('xPixels', 0):+}x {d.get('yPixels', 0):+}y" if d else 'no ink in one image'
        size = f"size {d.get('widthPixels', 0):+}w {d.get('heightPixels', 0):+}h" if d else ''
        print(f"  {name:24s} score={r['score']:.4f}  {shift}  {size}")
    print(f"\noverlay {out / 'overlay.png'}   diff {out / 'diff.png'}   json {out / 'comparison.json'}")
    print("overlay: ours = red channel, reference = blue; grey = the two agree.")


if __name__ == '__main__':
    main()
