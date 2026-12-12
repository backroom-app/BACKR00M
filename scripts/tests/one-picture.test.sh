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
out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/drawn 2>&1)
[[ $out == *'drawn picture edge'* ]] || { print -r -- "FAIL round 2's hand-drawn white edge passed: pictures are real Liquid Glass"; print -r -- "$out"; fail=1 }
out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/warped 2>&1)
[[ $out == *'glass warps picture'* ]] || { print -r -- "FAIL glass over the whole picture passed: it warps the image, so the glass stays on the rim"; print -r -- "$out"; fail=1 }
out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/ring 2>&1)
[[ $out == *'glass over picture'* ]] || { print -r -- "FAIL a glass ring laid over the picture passed: the owner's look (the Social top-bar picture, Dec 5) is the glass behind the picture, its edge lit around it"; print -r -- "$out"; fail=1 }
for case in overlay stroke; do
  out=$(ONE_PICTURE_BASELINE=$tmpdir/empty.baseline scripts/one-picture.sh $dir/$case 2>&1)
  [[ $out == *'picture edge is not the approved one'* ]] || { print -r -- "FAIL a picture edge with $case added passed: PictureEdge is exactly the approved glass behind the picture, nothing over it and no drawn line"; print -r -- "$out"; fail=1 }
done
out=$(scripts/one-picture.sh 2>&1) || { print -r -- "FAIL a picture in the app is round or shaped by hand:"; print -r -- "$out"; fail=1 }
exit $fail
