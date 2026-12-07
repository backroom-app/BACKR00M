#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
body() {
  [[ -f $2 ]] || return 0
  awk -v name="$1" '
    $0 ~ "func " name "\\(" { copying = 1 }
    copying { print }
    copying && /^    }$/ { exit }
  ' $2
}
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
motion=$app/Backend/Artwork/AnimatedArtworkService.swift
found=$(body videoURL $motion)
need "$found" 'ArtworkLimits.isMotionAddress(' "a module's motion cover address is used without the https check"
never "$found" 'hasPrefix("http")' "a module's plain http motion cover address is used"
need "$(body movieData $motion)" 'guard ArtworkLimits.isMotionAddress(remote) else' "a motion cover is downloaded from an address that is not https"
out=$tmpdir/motion-cover-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Artwork/ArtworkLimits.swift" scripts/tests/motion-cover/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the motion cover test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
