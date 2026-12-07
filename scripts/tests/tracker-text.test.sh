#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/tracker-text-test
swiftc -o "$out" "AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift" "AppleMusicReplica/Views/Shared/SongLength.swift" "AppleMusicReplica/Backend/Support/TagText.swift" "AppleMusicReplica/Backend/Models/MusicModels.swift" scripts/tests/tracker-text/main.swift 2>&1 || exit 1
"$out"
