#!/usr/bin/env python3
"""Segment the popover's leading edge by COVERAGE, not by gradient.

Why this exists: the first extractor found the leading edge as the strongest
horizontal gradient row. That oscillates, because during a Now Playing open
there are two crisp horizontal edges on screen at once — the expanding
glass/popover top and the album art's top/side. The tracker jumped between
them (16 -> 100 -> 80 -> 64 -> 282 in one run), so the fitted duration was
not trustworthy even though the motion window was.

The fix is a completely different signal, and it is what Apple's transition
actually means geometrically:

    rows ABOVE the leading edge still show the OLD screen (unchanged)
    rows BELOW it  already show the NEW content      (changed)

So for a reference frame taken just before the transition, per-row temporal
difference vs the current frame rises sharply at the leading edge. The top of
the sustained changed band IS the edge, with no gradient involved and no way
to confuse it with the album art (the art is *below* the edge and is part of
the new content).

Emits p(t) for the leading edge and fits easing + spring models.

Pure stdlib. Usage:
    segment.py <recording> [--width 195] [--json out.json]
"""
import json
import math
import os
import subprocess
import sys
import tempfile


def probe_size(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0",
         "-show_entries", "stream=width,height", "-of", "csv=p=0", path],
        capture_output=True, text=True, check=True).stdout.strip()
    w, h = out.split(",")[:2]
    return int(w), int(h)


def decode(path, width, fps, first, count):
    """Decode only the frames we need into memory as luma images."""
    sw, sh = probe_size(path)
    height = int(round(width * sh / sw / 2)) * 2
    with tempfile.NamedTemporaryFile(suffix=".raw", delete=False) as fh:
        raw_path = fh.name
    try:
        subprocess.run(
            ["ffmpeg", "-y", "-v", "error", "-i", path,
             "-vf", f"fps={fps},scale={width}:{height}",
             "-f", "rawvideo", "-pix_fmt", "rgb24", raw_path],
            check=True)
        raw = open(raw_path, "rb").read()
    finally:
        os.unlink(raw_path)
    n = width * height * 3
    frames = [raw[i:i + n] for i in range(0, len(raw) - n + 1, n)]
    return frames, width, height


def luma(f, w, h):
    out = bytearray(w * h)
    for i in range(w * h):
        j = i * 3
        out[i] = (f[j] * 77 + f[j + 1] * 150 + f[j + 2] * 29) >> 8
    return out


def row_delta(ref, cur, w, h):
    """Mean |diff| per row between two luma frames."""
    rows = [0.0] * h
    for y in range(h):
        p = y * w
        tot = 0
        for x in range(0, w, 2):
            d = ref[p + x] - cur[p + x]
            tot += d if d >= 0 else -d
        rows[y] = tot / (w / 2)
    return rows


def find_edge(rows, h, abs_thresh=6.0, sustain=6):
    """Topmost row where a sustained changed band begins.

    A single bright row is not coverage (could be a hairline or a scrub
    artifact), so the band must stay changed for `sustain` consecutive rows.
    """
    y = 0
    while y < h - sustain:
        if rows[y] > abs_thresh:
            ok = True
            for k in range(1, sustain):
                if rows[y + k] <= abs_thresh:
                    ok = False
                    break
            if ok:
                return y
            y += sustain
        else:
            y += 1
    return None


def motion_window(ls, w, h):
    deltas = [0.0]
    for k in range(1, len(ls)):
        d = 0
        for i in range(0, w * h, 5):
            d += abs(ls[k - 1][i] - ls[k][i])
        deltas.append(d / (w * h / 5))
    peak = max(deltas)
    thresh = max(0.3, peak * 0.12)
    hot = [k for k, d in enumerate(deltas) if d > thresh]
    return (hot[0], hot[-1]) if hot else (None, None), deltas


def ease_out_cubic(t):
    return 1 - (1 - t) ** 3


def ease_out_quart(t):
    return 1 - (1 - t) ** 4


def spring(zeta, omega):
    def f(t):
        if t <= 0:
            return 0.0
        if zeta < 1:
            wd = omega * math.sqrt(1 - zeta * zeta)
            env = math.exp(-zeta * omega * t)
            return 1 - env * (math.cos(wd * t)
                              + (zeta * omega / wd) * math.sin(wd * t))
        if abs(zeta - 1) < 1e-9:
            return 1 - math.exp(-omega * t) * (1 + omega * t)
        s = math.sqrt(zeta * zeta - 1)
        r1, r2 = -omega * (zeta - s), -omega * (zeta + s)
        c2 = -r1 / (r2 - r1)
        c1 = 1 - c2
        return 1 - (c1 * math.exp(r1 * t) + c2 * math.exp(r2 * t))
    return f


def fit(ts, ps, dur):
    best_e = None
    for name, fn in (("linear", lambda t: t),
                     ("easeOutCubic", ease_out_cubic),
                     ("easeOutQuart", ease_out_quart)):
        for k in range(41):
            d = dur * (0.6 + 0.02 * k)
            err = sum((fn(min(1.0, max(0.0, t / d))) - p) ** 2
                      for t, p in zip(ts, ps))
            r = math.sqrt(err / len(ts))
            if best_e is None or r < best_e[0]:
                best_e = (r, name, d)
    best_s = None
    for zi in range(41):
        zeta = 0.5 + 0.02 * zi
        for oi in range(46):
            omega = 5.0 + 0.2 * oi
            fn = spring(zeta, omega)
            err = sum((fn(t) - p) ** 2 for t, p in zip(ts, ps))
            r = math.sqrt(err / len(ts))
            if best_s is None or r < best_s[0]:
                best_s = (r, zeta, omega)
    return best_e, best_s


def main(argv):
    path = argv[1]
    width = 195
    fps = 60
    json_out = None
    i = 2
    while i < len(argv):
        if argv[i] == "--width":
            width = int(argv[i + 1]); i += 2
        elif argv[i] == "--json":
            json_out = argv[i + 1]; i += 2
        else:
            i += 1

    frames, w, h = decode(path, width, fps, 0, 0)
    print(f"{len(frames)} frames at {w}x{h} @ {fps}fps")
    ls = [luma(f, w, h) for f in frames]

    (f0, f1), deltas = motion_window(ls, w, h)
    if f0 is None:
        print("no motion")
        return 1
    print(f"motion: frames {f0}..{f1} = {(f1 - f0) / fps:.3f}s")

    # Reference: a few frames before motion starts, so the OLD screen is
    # what the per-row delta is measured against.
    ref = ls[max(0, f0 - 4)]
    lo, hi = max(0, f0 - 4), min(len(ls), f1 + 10)

    track = []
    for k in range(lo, hi):
        rows = row_delta(ref, ls[k], w, h)
        edge = find_edge(rows, h)
        track.append({"frame": k, "t": (k - lo) / fps, "edge_y": edge})

    seen = [(r["t"], r["edge_y"]) for r in track if r["edge_y"] is not None]
    if len(seen) < 4:
        print("edge not found; rows never produced a sustained band")
        return 1
    print("\nframe    t   edge_y")
    for r in track:
        e = r["edge_y"]
        print(f"{r['frame']:5d} {r['t']:6.3f}  {e if e is not None else '-'}")

    y_start = seen[0][1]
    y_end = min(e for _, e in seen)
    if y_start <= y_end:
        print(f"\nno upward travel ({y_start} -> {y_end}); cannot form p(t)")
        return 1
    print(f"\nleading edge travels {y_start} -> {y_end} px "
          f"(up {y_start - y_end}px of {h})")

    ts, ps = [], []
    for t, e in seen:
        p = (y_start - e) / (y_start - y_end)
        ts.append(t)
        ps.append(min(1.0, max(0.0, p)))

    # Sanity-check the track before fitting: a real spring/easing moves the
    # edge a bounded amount per frame. A one-frame leap means the detector
    # switched targets (e.g. latched onto a different edge once the open
    # settles). Report it, and fit only the longest leap-free run.
    leaps = []
    prev = None
    for r in track:
        if r["edge_y"] is None:
            continue
        if prev is not None and abs(r["edge_y"] - prev) > h * 0.12:
            leaps.append((r["frame"], prev, r["edge_y"]))
        prev = r["edge_y"]
    if leaps:
        print(f"\nWARNING: {len(leaps)} one-frame leaps "
              f"(> {h * 0.12:.0f}px), detector likely switched targets:")
        for fr, a, b in leaps:
            print(f"  frame {fr}: {a} -> {b}")
        segs, cur, prev = [], [], None
        for r in track:
            if r["edge_y"] is None:
                continue
            if prev is not None and abs(r["edge_y"] - prev) > h * 0.12:
                segs.append(cur)
                cur = []
            cur.append(r)
            prev = r["edge_y"]
        if cur:
            segs.append(cur)
        best = max((s for s in segs if len(s) > 2), key=len, default=None)
        if best:
            seen = [((r["frame"] - lo) / fps, r["edge_y"]) for r in best]
            print(f"  using {len(seen)} leap-free frames "
                  f"({seen[0][0]:.3f}s..{seen[-1][0]:.3f}s)")
            y_start = seen[0][1]
            y_end = min(e for _, e in seen)
            ts, ps = [], []
            if y_start != y_end:
                for t, e in seen:
                    ts.append(t)
                    ps.append(min(1.0, max(0.0,
                                (y_start - e) / (y_start - y_end))))

    # Re-zero time to the first tracked frame so the fit measures the
    # curve's SHAPE from movement onset, not from the pre-roll.
    if ts:
        t0 = ts[0]
        ts = [t - t0 for t in ts]

    if len(ts) < 2:
        print("\nno usable leap-free edge run to fit")
        return 1
    best_e, best_s = fit(ts, ps, max(f1 - f0, 1) / fps)
    print(f"\neasing: {best_e[1]} dur {best_e[2]:.3f}s rmse {best_e[0]:.4f}")
    print(f"spring: zeta {best_s[1]:.2f} omega {best_s[2]:.1f} "
          f"rmse {best_s[0]:.4f}")
    if best_s[0] < best_e[0]:
        zeta, omega = best_s[1], best_s[2]
        settle = 4.0 / (zeta * omega) if zeta * omega else 0
        print(f"=> SPRING wins. dampingRatio={zeta:.2f} "
              f"naturalFreq={omega:.1f} settle={settle:.3f}s")
    else:
        print("=> easing wins")

    if json_out:
        json.dump({"w": w, "h": h, "fps": fps,
                   "motion": {"f0": f0, "f1": f1},
                   "edge": {"start": y_start, "end": y_end},
                   "track": track,
                   "easing": {"name": best_e[1], "duration": best_e[2],
                              "rmse": best_e[0]},
                   "spring": {"zeta": best_s[1], "omega": best_s[2],
                              "rmse": best_s[0]}},
                  open(json_out, "w"), indent=1)
        print(f"wrote {json_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
