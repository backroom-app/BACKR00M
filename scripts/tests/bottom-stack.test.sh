#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/bottom-stack-test" AppleMusicReplica/Views/Shared/BottomStack.swift AppleMusicReplica/Views/Library/PageDotsPlacement.swift scripts/tests/bottom-stack/main.swift 2>&1 || exit 1
"$tmpdir/bottom-stack-test"
