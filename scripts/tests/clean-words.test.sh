#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/clean-words-test
swiftc -o "$out" Backroom/Core/Clean/WorkSafeWords.swift Backroom/Core/Clean/CleanPlan.swift scripts/tests/clean-words/main.swift 2>&1 || exit 1
"$out"
