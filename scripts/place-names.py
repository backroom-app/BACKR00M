import sys
from pathlib import Path

SKIPPED = {"PPLH", "PPLQ", "PPLW"}


def rows(source):
    for line in Path(source).read_text(encoding="utf-8").splitlines():
        fields = line.split("\t")
        if len(fields) < 15 or fields[6] != "P" or fields[7] in SKIPPED:
            continue
        name = " ".join(fields[1].split())
        if not name or "DUPLICATE OF" in name:
            continue
        yield name, round(float(fields[4]), 2), round(float(fields[5]), 2)


def main():
    if len(sys.argv) != 2:
        print("usage: python3 scripts/place-names.py cities1000.txt (from download.geonames.org/export/dump, CC BY 4.0)")
        return 2
    places = sorted(set(rows(sys.argv[1])), key=lambda p: (p[1], p[2], p[0]))
    out = Path(__file__).resolve().parent.parent / "Backroom/Resources/PlaceNames.tsv"
    out.write_text("".join(f"{name}\t{lat:g}\t{lon:g}\n" for name, lat, lon in places), encoding="utf-8")
    out.with_name("PlaceNames-ATTRIBUTION.txt").write_text("Place names from GeoNames (geonames.org), licensed CC BY 4.0.\n", encoding="utf-8")
    print(f"{len(places)} places in {out}")
    return 0


sys.exit(main())
