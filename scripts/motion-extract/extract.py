#!/usr/bin/env python3
"""Extract the Now Playing transition's motion from a reference recording.

The recording is the only 1:1 ground truth we have, so this turns it into
numbers the code can be held to, rather than a human describing what it
"looks like":

  1. decode      ffmpeg -> raw rgb24 at a fixed analysis size (no PIL needed)
  2. motion      per-frame change energy; finds the transition window
  3. top edge    the popover/glass leading edge, as the strongest horizontal
                 gradient per frame (the expanding surface)
  4. art box     the album-art square, as the largest near-square dark region
  5. progress    p(t) for the leading edge, normalised bar-top -> fullscreen
  6. fit         best timing model (easing family + duration + spring zeta),
                 which is what actually gets wired into the animator

Pure stdlib. Usage:
    extract.py <recording.mp4|.mov> [--width 195] [--json out.json]
"""
import json
import math
import os
import subprocess
import sys
import tempfile


# ---------------------------------------------------------------- decoding

def probe_size(path):
    """Decoded pixel size of the source, from ffprobe."""
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0",
         "-show_entries", "stream=width,height", "-of", "csv=p=0", path],
        capture_output=True, text=True, check=True).stdout.strip()
    w, h = out.split(",")[:2]
    return int(w), int(h)


def decode(path, width, fps):
    """Decode to raw rgb24 at `width`, aspect preserved."""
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


# ---------------------------------------------------------------- analysis

def luma_frame(f, w, h):
    out = bytearray(w * h)
    for i in range(w * h):
        j = i * 3
        out[i] = (f[j] * 77 + f[j + 1] * 150 + f[j + 2] * 29) >> 8
    return out


def frame_delta(a, b, w, h, stride=3):
    tot = 0
    n = 0
    for i in range(0, w * h, stride):
        tot += abs(a[i] - b[i])
        n += 1
    return tot / n if n else 0.0


def top_edge(L, w, h, y_lo, y_hi):
    """Strongest horizontal gradient row in [y_lo, y_hi].

    The expanding glass surface presents a crisp top boundary (rounded
    corners + hairline + shadow), so the row whose pixels differ most from
    the row above it is that leading edge, independent of colour.
    """
    best_y, best_v = None, 0.0
    for y in range(max(1, y_lo), min(h, y_hi)):
        p = y * w
        q = p - w
        tot = 0
        for x in range(0, w, 2):
            tot += abs(L[p + x] - L[q + x])
        v = tot / (w / 2)
        if v > best_v:
            best_v, best_y = v, y
    return best_y, best_v


def art_box(L, w, h, dark=34):
    """Bounding box of the largest near-square dark region.

    Donda's cover is flat black: a big square of near-zero luminance with a
    crisp edge against the (blurred, therefore lighter) backdrop. Row runs of
    dark pixels give candidate spans; the squarest large one is the art.
    """
    runs = []
    for y in range(int(h * 0.05), int(h * 0.92)):
        p = y * w
        x = 0
        while x < w:
            if L[p + x] < dark:
                s = x
                while x < w and L[p + x] < dark:
                    x += 1
                if x - s > w * 0.06:
                    runs.append((y, s, x))
            else:
                x += 1
    if not runs:
        return None
    # Group runs into bands of contiguous rows with similar x-extent.
    bands = []
    cur = [runs[0]]
    for r in runs[1:]:
        py, ps, pe = cur[-1]
        if r[0] - py <= 2 and abs(r[1] - ps) < w * 0.12 and abs(r[2] - pe) < w * 0.12:
            cur.append(r)
        else:
            bands.append(cur)
            cur = [r]
    bands.append(cur)
    best = None
    for band in bands:
        y0, y1 = band[0][0], band[-1][0]
        x0 = min(b[1] for b in band)
        x1 = max(b[2] for b in band)
        bw, bh = x1 - x0, y1 - y0
        if bw < w * 0.10 or bh < h * 0.04:
            continue
        aspect = bw / bh if bh else 99
        if not (0.7 < aspect < 1.45):
            continue
        score = bw * bh
        if best is None or score > best[0]:
            best = (score, x0, y0, x1, y1)
    if best is None:
        return None
    return best[1], best[2], best[3], best[4]


# ------------------------------------------------------------------ fitting

def ease_models():
    def ease_out_cubic(t):
        return 1 - (1 - t) ** 3

    def ease_out_quart(t):
        return 1 - (1 - t) ** 4

    def ease_out_expo(t):
        return 1 if t >= 1 else 1 - 2 ** (-10 * t)

    def ease_out_back(t):
        c1, c3 = 1.70158, 2.70158
        return 1 + c3 * (t - 1) ** 3 + c1 * (t - 1) ** 2

    def linear(t):
        return t

    return {
        "linear": linear,
        "easeOutCubic": ease_out_cubic,
        "easeOutQuart": ease_out_quart,
        "easeOutExpo": ease_out_expo,
        "easeOutBack": ease_out_back,
    }


def spring_model(zeta, omega):
    """Normalised step response of a damped spring, 0 -> 1."""
    def f(t):
        if t <= 0:
            return 0.0
        if zeta < 1:
            wd = omega * math.sqrt(1 - zeta * zeta)
            env = math.exp(-zeta * omega * t)
            return 1 - env * (math.cos(wd * t) + (zeta * omega / wd) * math.sin(wd * t))
        if abs(zeta - 1) < 1e-6:
            return 1 - math.exp(-omega * t) * (1 + omega * t)
        s = math.sqrt(zeta * zeta - 1)
        r1 = -omega * (zeta - s)
        r2 = -omega * (zeta + s)
        c2 = -r1 / (r2 - r1)
        c1 = 1 - c2
        return 1 - (c1 * math.exp(r1 * t) + c2 * math.exp(r2 * t))
    return f


def fit_progress(ts, ps, dur_guess):
    """Best (family, duration) and best spring, by RMSE against p(t)."""
    best = None
    for name, fn in ease_models().items():
        for dur in [dur_guess * (0.7 + 0.02 * k) for k in range(31)]:
            err = 0.0
            for t, p in zip(ts, ps):
                x = min(1.0, max(0.0, t / dur))
                err += (fn(x) - p) ** 2
            rmse = math.sqrt(err / len(ts))
            if best is None or rmse < best[0]:
                best = (rmse, {"kind": "easing", "name": name, "duration": dur})
    eas = best

    best_s = None
    for zeta in [0.55 + 0.02 * k for k in range(31)]:
        for omega in [6 + 0.4 * k for k in range(36)]:
            fn = spring_model(zeta, omega)
            err = 0.0
            for t, p in zip(ts, ps):
                err += (fn(t) - p) ** 2
            rmse = math.sqrt(err / len(ts))
            if best_s is None or rmse < best_s[0]:
                best_s = (rmse, {"kind": "spring", "zeta": zeta, "omega": omega,
                                 "settle": 4.0 / (zeta * omega) if zeta * omega else 0})
    return eas, best_s


# --------------------------------------------------------------------- main

def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    path = argv[1]
    width = 195
    fps = 60
    json_out = None
    i = 2
    while i < len(argv):
        if argv[i] == "--width":
            width = int(argv[i + 1]); i += 2
        elif argv[i] == "--fps":
            fps = int(argv[i + 1]); i += 2
        elif argv[i] == "--json":
            json_out = argv[i + 1]; i += 2
        else:
            i += 1

    frames, w, h = decode(path, width, fps)
    ls = [luma_frame(f, w, h) for f in frames]
    print(f"source: {path}")
    print(f"decoded: {len(frames)} frames at {w}x{h}, {fps}fps")

    # 1) motion window
    deltas = [0.0] + [frame_delta(ls[k - 1], ls[k], w, h) for k in range(1, len(ls))]
    peak = max(deltas)
    thresh = max(0.35, peak * 0.12)
    hot = [k for k, d in enumerate(deltas) if d > thresh]
    if not hot:
        print("no motion found")
        return 1
    f0, f1 = hot[0], hot[-1]
    print(f"\nmotion: frames {f0}..{f1}  "
          f"(t {f0/fps:.2f}s..{f1/fps:.2f}s = {(f1-f0)/fps:.3f}s)")

    # 2) leading edge + art box per frame
    y_lo, y_hi = int(h * 0.02), int(h * 0.75)
    track = []
    for k in range(max(0, f0 - 6), min(len(ls), f1 + 12)):
        ey, ev = top_edge(ls[k], w, h, y_lo, y_hi)
        box = art_box(ls[k], w, h)
        track.append({"frame": k, "t": k / fps, "edge_y": ey, "edge_v": round(ev, 2),
                      "art": box})

    print("\nframe     t   edge_y  edge_strength  art_box(x0,y0,x1,y1)")
    for r in track:
        b = r["art"]
        bs = f"{b}" if b else "-"
        print(f"{r['frame']:5d} {r['t']:6.2f}  {r['edge_y'] if r['edge_y'] is not None else '-':>5}  {r['edge_v']:11.2f}  {bs}")

    # 3) progress from the edge path: bar top -> fullscreen top
    ys = [r["edge_y"] for r in track if r["edge_v"] > 0.8]
    if len(ys) >= 4:
        y_start, y_end = ys[0], ys[-1]
        print(f"\nedge path: {y_start} -> {y_end} (px, analysis space)")
        ts, ps = [], []
        for r in track:
            if r["edge_v"] <= 0.8:
                continue
            if y_start == y_end:
                continue
            p = (y_start - r["edge_y"]) / (y_start - y_end)
            if -0.15 <= p <= 1.15:
                ts.append(r["t"] - track[0]["t"])
                ps.append(min(1.0, max(0.0, p)))
        if len(ts) > 6:
            eas, spr = fit_progress(ts, ps, max(f1 - f0, 1) / fps)
            print(f"\nbest easing fit: {eas[1]['name']} "
                  f"duration {eas[1]['duration']:.3f}s  (rmse {eas[0]:.4f})")
            print(f"best spring fit: zeta {spr[1]['zeta']:.2f} "
                  f"omega {spr[1]['omega']:.1f} "
                  f"(settle ~{spr[1]['settle']:.3f}s, rmse {spr[0]:.4f})")
            better = "spring" if spr[0] < eas[0] else "easing"
            print(f"=> {better} explains the recording better")

    if json_out:
        with open(json_out, "w") as fh:
            json.dump({"source": path, "w": w, "h": h, "fps": fps,
                       "motion": {"f0": f0, "f1": f1,
                                  "seconds": (f1 - f0) / fps},
                       "track": track}, fh, indent=1)
        print(f"\nwrote {json_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
