#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
out=$tmpdir/title-feature-test
if ! swiftc -swift-version 6 -o "$out" "$app/Core/Tracker/TrackerRules+Text.swift" "$app/Core/Shared/SongLength.swift" \
    "$app/Core/Support/TagText.swift" "$app/Core/Models/MusicModels.swift" scripts/tests/title-feature/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the title feature test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out"
