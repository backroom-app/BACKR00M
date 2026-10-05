#!/usr/bin/env python3
"""Overlay two screenshots 50/50 for fine-tuning against a trace.

Usage:
    python3 scripts/overlay.py REFERENCE.png OURS.png [-o out.png] [--diff] [--crop]

    REFERENCE  the Apple Music screenshot (or the trace render)
    OURS       the app screenshot
    -o         output path (default: <ours>-overlay.png next to OURS)
    --diff     also write <out>-diff.png: absolute per-pixel difference,
               boosted, so misalignment shows as bright edges
    --crop     crop both to the common size instead of scaling

Both images are scaled to the reference's pixel size so a 1170x2532 phone
screenshot lines up with any other same-aspect capture.
"""
import argparse
import os
import sys

from PIL import Image, ImageChops, ImageEnhance


def load(path, size):
    im = Image.open(path).convert("RGB")
    if im.size != size:
        im = im.resize(size, Image.LANCZOS)
    return im


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("reference")
    ap.add_argument("ours")
    ap.add_argument("-o", "--out")
    ap.add_argument("--diff", action="store_true")
    ap.add_argument("--crop", action="store_true")
    ap.add_argument("--tint-ref", choices=["none", "blue"], default="none",
                    help="colour the REFERENCE so it reads apart in the blend")
    ap.add_argument("--tint-ours", choices=["none", "red"], default="none",
                    help="colour OUR screenshot so it reads apart in the blend")
    args = ap.parse_args()

    ref = Image.open(args.reference).convert("RGB")
    ours = Image.open(args.ours).convert("RGB")

    if args.crop:
        w = min(ref.width, ours.width)
        h = min(ref.height, ours.height)
        ref = ref.crop((0, 0, w, h))
        ours = ours.crop((0, 0, w, h))
        size = (w, h)
    else:
        size = ref.size

    ref = load(args.reference, size)
    ours = load(args.ours, size)

    if args.tint_ref == "blue":
        # Reference -> luminance -> blue ramp. Anything the real app draws
        # shows up blue; anything only ours draws stays neutral.
        lum = ref.convert("L")
        ref = Image.merge("RGB", [
            lum.point(lambda v: 0),
            lum.point(lambda v: int(v * 0.35)),
            lum,
        ])

    if args.tint_ours == "red":
        lum = ours.convert("L")
        ours = Image.merge("RGB", [
            lum,
            lum.point(lambda v: int(v * 0.35)),
            lum.point(lambda v: 0),
        ])

    # 50/50 blend: where the two line up the result looks like a normal
    # screenshot; where they don't you get a soft double-image.
    blend = Image.blend(ref, ours, 0.5)

    out = args.out or os.path.splitext(args.ours)[0] + "-overlay.png"
    blend.save(out)
    print("wrote", out, size)

    if args.diff:
        diff = ImageChops.difference(ref, ours)
        diff = ImageEnhance.Contrast(diff).enhance(2.0)
        diff = ImageEnhance.Brightness(diff).enhance(2.5)
        dpath = os.path.splitext(out)[0] + "-diff.png"
        diff.save(dpath)
        print("wrote", dpath)


if __name__ == "__main__":
    sys.exit(main())
