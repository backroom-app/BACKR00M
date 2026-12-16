#!/bin/zsh
cd "${0:A:h}/../.."
command -v swiftc >/dev/null 2>&1 || exec scripts/skip-step.sh "swift-parse test: no swiftc, skipped"
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
mkdir -p $tmpdir/Backroom/Views/NowPlaying $tmpdir/Backroom/Core
print -r -- 'struct Fine { let x = 1 }' > $tmpdir/Backroom/Core/Fine.swift
AMR_GUARD_ROOT=$tmpdir scripts/swift-parse.sh || { print "swift-parse failed on a file that parses"; exit 1 }
print -r -- 'func broken( {' > $tmpdir/Backroom/Views/NowPlaying/Broken.swift
out=$(AMR_GUARD_ROOT=$tmpdir scripts/swift-parse.sh 2>&1) && { print "swift-parse passed a file that does not parse"; exit 1 }
[[ $out == *Broken.swift* ]] || { print -r -- "swift-parse did not name the broken file: $out"; exit 1 }
