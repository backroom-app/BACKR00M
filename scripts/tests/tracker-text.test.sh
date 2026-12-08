#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/tracker-text-test
swiftc -o "$out" "Backroom/Backend/Tracker/TrackerRules+Text.swift" "Backroom/Views/Shared/SongLength.swift" "Backroom/Backend/Support/TagText.swift" "Backroom/Backend/Models/MusicModels.swift" scripts/tests/tracker-text/main.swift 2>&1 || exit 1
"$out"
