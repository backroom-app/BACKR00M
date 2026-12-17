#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/one-picture
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
: > $tmpdir/empty.baseline
fail=0
out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/good 2>&1) || { print -r -- "FAIL good pictures were flagged:"; print -r -- "$out"; fail=1 }
out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/bad 2>&1)
[[ $? -eq 0 ]] && { print -r -- "FAIL round or hand-shaped pictures passed the guard"; fail=1 }
for f in RoundArt RoundClip HandCorner RawImage RoundRing RoundTile OldInitial; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "FAIL guard missed $f.swift"; fail=1 }
done
for case in plain glassover plate edge drawn warped ring overlay stroke lined fixed untinted refracting soft dockdrawn unlit refractive; do
  out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/$case 2>&1)
  [[ $out == *'picture glass'* ]] || { print -r -- "FAIL a picture whose rim is not the Dock's glass (DockGlass: Apple's clear glass, no fog, lit by the Dock's key/fill rim), or with a drawn stroke, tint, plate, shadow or changed edge refraction ($case), passed (owner, Dec 16: the rim comes from real glass lighting, like the macOS Dock; drawn strokes and tints look fake; edge refraction stays stock)"; print -r -- "$out"; fail=1 }
done
out=$(scripts/one-picture.sh 2>&1) || { print -r -- "FAIL a picture in the app is round or shaped by hand:"; print -r -- "$out"; fail=1 }
exit $fail
