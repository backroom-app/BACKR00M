#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/page-swipe-test
swiftc -o "$out" AppleMusicReplica/Views/Shared/PageSwipeLanding.swift scripts/tests/page-swipe/fidget.swift scripts/tests/page-swipe/main.swift 2>&1 || exit 1
"$out"
