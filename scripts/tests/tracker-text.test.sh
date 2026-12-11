#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/tracker-text-test
swiftc -o "$out" "Backroom/Core/Tracker/TrackerRules+Text.swift" "Backroom/Core/Shared/SongLength.swift" "Backroom/Core/Support/TagText.swift" "Backroom/Core/Models/MusicModels.swift" scripts/tests/tracker-text/main.swift 2>&1 || exit 1
"$out"
