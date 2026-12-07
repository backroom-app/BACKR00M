#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
out=$tmpdir/title-feature-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Tracker/TrackerRules+Text.swift" "$app/Views/Shared/SongLength.swift" \
    "$app/Backend/Support/TagText.swift" "$app/Backend/Models/MusicModels.swift" scripts/tests/title-feature/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the title feature test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out"
