#!/usr/bin/env python3
import argparse
import hashlib
import json
import math
import os
import sys

SIDE = 0.5
SCALE = 100_000
MILE = 0.44704
KNOT = 0.514444


def speed_limit(tag):
    first = (tag or "").split(";")[0].strip().lower()
    digits = ""
    for ch in first:
        if ch.isdigit() or ch == ".":
            digits += ch
        else:
            break
    if not digits:
        return None
    try:
        value = float(digits)
    except ValueError:
        return None
    if value <= 0:
        return None
    unit = first[len(digits):].strip()
    if unit in ("", "km/h", "kmh", "kph"):
        return value / 3.6
    if unit == "mph":
        return value * MILE
    if unit == "knots":
        return value * KNOT
    return None


def tile_of(lat, lon):
    return (math.floor(lat / SIDE) * SIDE + 0.0, math.floor(lon / SIDE) * SIDE + 0.0)


def name(tile):
    return f"{tile[0] + 0.0:.1f}_{tile[1] + 0.0:.1f}"


def tiles_touching(a, b):
    low = tile_of(min(a[0], b[0]), min(a[1], b[1]))
    high = tile_of(max(a[0], b[0]), max(a[1], b[1]))
    found = []
    lat = low[0]
    while lat <= high[0]:
        lon = low[1]
        while lon <= high[1]:
            found.append((lat, lon))
            lon += SIDE
        lat += SIDE
    return found


def features(path):
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            line = line.strip().lstrip("\x1e")
            if line:
                yield json.loads(line)


def way_id(feature):
    raw = feature.get("id", feature.get("properties", {}).get("@id"))
    return str(raw)


def build(inputs, regions):
    seen = set()
    tiles = {}
    for path in inputs:
        for feature in features(path):
            ident = way_id(feature)
            if ident in seen:
                continue
            seen.add(ident)
            geometry = feature.get("geometry") or {}
            if geometry.get("type") != "LineString":
                continue
            limit = speed_limit((feature.get("properties") or {}).get("maxspeed"))
            if limit is None:
                continue
            points = [(round(lat * SCALE), round(lon * SCALE)) for lon, lat in geometry.get("coordinates", [])]
            if len(points) < 2:
                continue
            runs = {}
            for index in range(len(points) - 1):
                a = (points[index][0] / SCALE, points[index][1] / SCALE)
                b = (points[index + 1][0] / SCALE, points[index + 1][1] / SCALE)
                for tile in tiles_touching(a, b):
                    tile_runs = runs.setdefault(tile, [])
                    if tile_runs and tile_runs[-1][1] == index:
                        tile_runs[-1][1] = index + 1
                    else:
                        tile_runs.append([index, index + 1])
            for tile, tile_runs in runs.items():
                for start, end in tile_runs:
                    tiles.setdefault(tile, []).append((ident, round(limit, 2), points[start:end + 1]))
    covered = set()
    for south, west, north, east in regions:
        low = tile_of(min(south, north), min(west, east))
        high = tile_of(max(south, north), max(west, east))
        lat = low[0]
        while lat <= high[0]:
            lon = low[1]
            while lon <= high[1]:
                covered.add((lat, lon))
                lon += SIDE
            lat += SIDE
    return tiles, covered


def sort_key(ident):
    digits = "".join(ch for ch in ident if ch.isdigit())
    return (int(digits) if digits else 0, ident)


def encode(ways):
    out = []
    for _, limit, points in sorted(ways, key=lambda way: (sort_key(way[0]), way[2][0])):
        flat = [points[0][0], points[0][1]]
        for before, after in zip(points, points[1:]):
            flat += [after[0] - before[0], after[1] - before[1]]
        out.append({"l": limit, "p": flat})
    return json.dumps({"v": 1, "ways": out}, separators=(",", ":")) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", required=True)
    parser.add_argument("--regions", required=True)
    parser.add_argument("--built", required=True)
    parser.add_argument("inputs", nargs="+")
    args = parser.parse_args()
    with open(args.regions, encoding="utf-8") as handle:
        regions = [region["box"] for region in json.load(handle)["regions"] if "box" in region]
    tiles, covered = build(args.inputs, regions)
    folder = os.path.join(args.out, "v1")
    os.makedirs(folder, exist_ok=True)
    manifest = {}
    for tile in sorted(set(tiles) | covered):
        if tile not in tiles:
            manifest[name(tile)] = ""
            continue
        text = encode(tiles[tile])
        with open(os.path.join(folder, name(tile) + ".json"), "w", encoding="utf-8") as handle:
            handle.write(text)
        manifest[name(tile)] = hashlib.sha256(text.encode()).hexdigest()[:16]
    with open(os.path.join(folder, "manifest.json"), "w", encoding="utf-8") as handle:
        handle.write(json.dumps({"v": 1, "built": args.built, "tiles": manifest}, separators=(",", ":"), sort_keys=True) + "\n")
    print(f"tiles: {len(tiles)} with roads, {len(covered - set(tiles))} covered without limits", file=sys.stderr)


if __name__ == "__main__":
    main()
