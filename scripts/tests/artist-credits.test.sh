#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
out=$tmpdir/artist-credits-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Library/ArtistCredits.swift" "$app/Backend/Library/TagFold.swift" \
    scripts/tests/artist-credits/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the artist credits test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out"
