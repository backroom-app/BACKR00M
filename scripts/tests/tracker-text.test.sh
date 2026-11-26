#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/tracker-text-test
swiftc -o "$out" "AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift" scripts/tests/tracker-text/main.swift 2>&1 || exit 1
"$out"
