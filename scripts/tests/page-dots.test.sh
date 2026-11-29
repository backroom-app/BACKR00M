#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/page-dots-test
swiftc -D DEBUG -o "$out" AppleMusicReplica/Views/HomePage.swift AppleMusicReplica/Views/BottomStack.swift AppleMusicReplica/Views/PageDotsPlacement.swift scripts/tests/page-dots/main.swift 2>&1 || exit 1
"$out"
