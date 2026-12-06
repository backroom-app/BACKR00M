#!/usr/bin/env python3
"""Overlay + measure the Search screen against the designer's trace.

The reference is the screenshot embedded in
`~/Downloads/apple music clone/Apple Search REsults.svg`. It is extracted here
byte-for-byte (see `reference.png`, and `--extract`) and only ever *measured* —
nobody has to look at it for the numbers below to be meaningful.

This is a thin wrapper: `scripts/album-snapshots/workflow.py` already does the
hard part (strict same-size comparison, per-region ink/edge/pixel scoring, a
red/blue overlay and a boosted diff), so the output is identical in shape to
the album rig's — only the regions differ.

    python3 scripts/search-snapshots/compare.py OURS.png
    python3 scripts/search-snapshots/compare.py --capture        # screenshot the booted simulator
    python3 scripts/search-snapshots/compare.py OURS.png --extract  # re-extract reference from the SVG

A capture is worth nothing unless the app is *on the Search screen with a query
typed* — the trace is a results screen, so the rows only line up if ours is too.
"""
import argparse
import subprocess
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SVG = Path.home() / 'Downloads/apple music clone/Apple Search REsults.svg'

sys.path.insert(0, str(ROOT / 'scripts/album-snapshots'))
import workflow as w  # noqa: E402  (the album rig's engine, reused on purpose)

# Regions are the trace's own coordinates, in its 1170x2532 pixel space, so a
# region box is a claim about where something is *supposed* to be. `inkDelta`
# then reports how far off ours is, in pixels, with no scaling or registration
# to hide a shift.
REGIONS = {
    # The scope switcher: a 1050x144 pill at x=60, corner radius 72 (full).
    'switcher_pill': (60, 141, 1110, 285),
    'switcher_left_segment': (66, 147, 580, 279),
    'switcher_right_segment': (590, 147, 1104, 279),
    'switcher_label_left': (150, 180, 500, 250),
    'switcher_label_right': (735, 180, 965, 250),
    # Search suggestions: 49x49 glyph at x=66, text at x=137, 156 px pitch.
    'suggestion_icon_1': (66, 369, 115, 418),
    'suggestion_text_1': (137, 369, 435, 423),
    'suggestion_icon_2': (66, 525, 115, 574),
    'suggestion_text_2': (137, 525, 340, 579),
    'divider_1': (60, 460, 1122, 476),
    # The first result row: 168x168 artwork at x=60, title at x=265.
    'row_art_1': (60, 813, 228, 981),
    'row_title_1': (265, 848, 700, 896),
    'row_subtitle_1': (265, 904, 700, 952),
    'row_chevron_1': (1088, 880, 1108, 915),
    'row_art_2': (60, 1041, 228, 1209),
    'row_art_3': (60, 1269, 228, 1437),
    # The music-video row is the odd one: 299x168 artwork (16:9), and a 3-dot
    # menu at x=1045 where the album rows have a chevron.
    'video_art': (60, 1497, 359, 1665),
    'video_title': (398, 1531, 1010, 1585),
    'video_dots': (1045, 1566, 1090, 1590),
}


def extract(out=HERE / 'reference.png'):
    """Pull the embedded screenshot out of the SVG without opening it."""
    import base64
    import re
    svg = SVG.read_text(encoding='utf8', errors='replace')
    match = re.search(r'href="data:image/png;base64,([^"]+)"', svg)
    if not match:
        sys.exit(f'no embedded PNG in {SVG}')
    out.write_bytes(base64.b64decode(match.group(1)))
    print(f'extracted {out} {Image.open(out).size}')
    return out


def capture(out, device='booted'):
    """Screenshot the simulator, which must be showing the Search results."""
    out.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['xcrun', 'simctl', 'io', device, 'screenshot', str(out)], check=True)
    print(f'captured {out} {Image.open(out).size}')
    return out


# Element pairs whose absolute position differs *on purpose*: we draw a big
# "Search" title and the trace does not, so the scope switcher lands 326 px
# lower. A full-screen blend then aligns nothing useful — our white label glyphs
# sit on the trace's suggestion-row text, and that accidental red+blue overlap
# reads as purple "agreement" while comparing two unrelated things. Cropping
# both images to the same element is the only honest 1:1 read of the control.
# (label) -> (reference box, our box), both in the 1170x2532 pixel space.
PAIRS = {
    'switcher': ((60, 141, 1110, 285), (60, 467, 1110, 611)),
}


def pairs(reference_path, ours_path, out, only=None):
    """Same-element crops, blended ours-red / reference-blue, and scored."""
    reference = Image.open(reference_path).convert('RGB')
    ours = Image.open(ours_path).convert('RGB')
    out = Path(out) / 'pairs'
    out.mkdir(parents=True, exist_ok=True)
    for name, (ref_box, our_box) in PAIRS.items():
        if only and name != only:
            continue
        ref = reference.crop(ref_box)
        got = ours.crop(our_box)
        if ref.size != got.size:
            side = (min(ref.width, got.width), min(ref.height, got.height))
            ref, got = ref.crop((0, 0, *side)), got.crop((0, 0, *side))
        zero = Image.new('L', ref.size)
        Image.merge('RGB', (got.convert('L'), zero, ref.convert('L'))).save(out / f'{name}.png')
        result = w.measure(ref, got, {name: (0, 0, ref.width, ref.height)})[name]
        delta = result['inkDelta'] or {}
        print(f"pair {name:10s} {ref.width}x{ref.height}px  score={result['score']:.4f} "
              f"shift {delta.get('xPixels', 0):+}x {delta.get('yPixels', 0):+}y "
              f"size {delta.get('widthPixels', 0):+}w {delta.get('heightPixels', 0):+}h")
        print(f"            {out / f'{name}.png'}  (ours red, trace blue, purple = agree)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('ours', nargs='?', help='our Search screenshot (1170x2532)')
    ap.add_argument('--capture', action='store_true', help='screenshot the booted simulator instead')
    ap.add_argument('--device', default='booted', help='simulator udid for --capture')
    ap.add_argument('--reference', default=str(HERE / 'reference.png'))
    ap.add_argument('-o', '--out', default=str(HERE / 'results/current'))
    ap.add_argument('--extract', action='store_true', help='re-extract reference.png from the SVG, then exit')
    ap.add_argument('--pairs', nargs='?', const='all', help='same-element crop comparison (default: all)')
    args = ap.parse_args()

    if args.extract:
        extract(Path(args.reference))
        return
    if not Path(args.reference).exists():
        extract(Path(args.reference))

    out = Path(args.out)
    ours = Path(args.ours) if args.ours else capture(out / 'ours.png', args.device)
    if args.pairs:
        pairs(args.reference, ours, out, None if args.pairs == 'all' else args.pairs)
    report = w.compare(args.reference, ours, out, regions=REGIONS)

    # Also write the overlay and diff under a name that carries the capture's
    # hash. Preview does not reliably reload a file that changes underneath an
    # open window, so overwriting `overlay.png` every run means the picture on
    # screen can silently be an older revision while the file on disk is newer.
    # A hash-named copy cannot be stale.
    import hashlib
    import shutil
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
