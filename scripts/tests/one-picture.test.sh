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
for case in plain glassover plate edge drawn warped ring overlay stroke lined fixed untinted refracting; do
  out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/$case 2>&1)
  [[ $out == *'picture glass'* ]] || { print -r -- "FAIL a picture without the stock glass rim over its edge, with glass over the whole image, a shadow plate or a drawn edge line ($case), passed (owner, Dec 15: the image sharp with Apple's Liquid Glass rim over it, like the Search cards in his screenshot)"; print -r -- "$out"; fail=1 }
done
out=$(scripts/one-picture.sh 2>&1) || { print -r -- "FAIL a picture in the app is round or shaped by hand:"; print -r -- "$out"; fail=1 }
exit $fail
