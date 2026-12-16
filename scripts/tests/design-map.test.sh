#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
cp -R scripts/tests/design-map/Backroom $tmpdir/
mkdir -p $tmpdir/docs
fail=0
print -r -- "old map" > $tmpdir/docs/DESIGN-MAP.md
DESIGN_MAP_ROOT=$tmpdir scripts/design-map.sh >/dev/null 2>&1 && { print -r -- "a stale map passed"; fail=1 }
DESIGN_MAP_ROOT=$tmpdir scripts/design-map.sh --write || fail=1
DESIGN_MAP_ROOT=$tmpdir scripts/design-map.sh || { print -r -- "a fresh map failed"; fail=1 }
map=$(<$tmpdir/docs/DESIGN-MAP.md)
for want in '**StatsCard** (`Stats/StatsCard.swift`)' '- spacing 8: `Design.Space.m` (line 5)' '- padding 14: `Design.Stats.chartTop` (line 6)' '| `Design.Space.l` | 12 | 0 | unused |'; do
  print -r -- "$map" | grep -qF -- "$want" || { print -r -- "map is missing: $want"; fail=1 }
done
print -r -- "$map" | grep -q 'line 6).*Design.Space.l\|Design.Space.l.*(line 6)' && { print -r -- "a name inside a string was counted"; fail=1 }
exit $fail
