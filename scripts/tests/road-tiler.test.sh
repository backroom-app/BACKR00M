#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
here=scripts/tests/road-tiler
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
python3 scripts/roads/tile.py --out $tmpdir --regions $here/regions.json --built 2026-12-01 $here/florida.geojsonseq $here/georgia.geojsonseq 2>/dev/null || { print -r -- "FAIL the road tiler does not run on the fixture"; exit 1 }
diff -r $tmpdir/v1 Tests/RoadPacks/v1 >/dev/null || { print -r -- "FAIL the road tiler's packs differ from Tests/RoadPacks/v1, which RoadPackTests reads (the app and the tiler must agree on the v1 format)"; diff -r $tmpdir/v1 Tests/RoadPacks/v1 | head -5; fail=1 }
out=$(python3 - <<'PY'
import importlib.util
spec = importlib.util.spec_from_file_location("tile", "scripts/roads/tile.py")
tile = importlib.util.module_from_spec(spec); spec.loader.exec_module(tile)
cases = {"55 mph": 55 * 0.44704, "90": 25.0, "50 km/h": 50 / 3.6, "60;50": 60 / 3.6, "10 knots": 10 * 0.514444,
         "none": None, "signals": None, "walk": None, "US:urban": None, "": None, "fast": None, "0": None}
bad = [tag for tag, want in cases.items() if (tile.speed_limit(tag) is None) != (want is None) or (want is not None and abs(tile.speed_limit(tag) - want) > 1e-9)]
print(" ".join(bad))
print(tile.name(tile.tile_of(-0.2, -0.0001)), tile.name(tile.tile_of(0.0, 0.0)))
PY
)
[[ ${out%%$'\n'*} == "" ]] || { print -r -- "FAIL the tiler reads these maxspeed tags unlike SpeedLimit.parse: ${out%%$'\n'*}"; fail=1 }
[[ ${out#*$'\n'} == "-0.5_-0.5 0.0_0.0" ]] || { print -r -- "FAIL the tiler names tiles unlike RoadTile.name (got ${out#*$'\n'})"; fail=1 }
wf=.github/workflows/road-packs.yml
[[ -f $wf ]] || { print -r -- "FAIL no road-packs workflow builds the packs"; exit 1 }
grep -qF 'python3 scripts/roads/tile.py' $wf || { print -r -- "FAIL the workflow does not build packs with scripts/roads/tile.py"; fail=1 }
grep -qF 'osmium tags-filter' $wf && grep -qF 'w/highway' $wf && grep -qF 'w/maxspeed' $wf || { print -r -- "FAIL the workflow does not keep only highways with a maxspeed"; fail=1 }
grep -qF 'backroom-roads' $wf && grep -qF -- '--content-encoding gzip' $wf || { print -r -- "FAIL the workflow does not upload gzip packs to the backroom-roads bucket"; fail=1 }
grep -qF 'secrets.CLOUDFLARE_API_TOKEN' $wf || { print -r -- "FAIL the workflow does not read the Cloudflare token from the CLOUDFLARE_API_TOKEN secret"; fail=1 }
grep -qE '^ *- cron:' $wf && grep -qF 'workflow_dispatch' $wf || { print -r -- "FAIL the packs are not rebuilt monthly and by hand"; fail=1 }
app=$PWD/Backroom
packs=$app/Backend/History/RoadPacks.swift
grep -qF 'RoadPack.parse(' $packs && grep -qF 'RoadManifest.parse(' $packs && grep -qF 'case .overpass' $packs || { print -r -- "FAIL the app does not read our packs and the manifest, with Overpass only for tiles the packs do not cover"; fail=1 }
exit $fail
