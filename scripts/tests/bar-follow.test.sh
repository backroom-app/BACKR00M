#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/bar-follow-test
swiftc -o "$out" AppleMusicReplica/Views/Onboarding/BarFollow.swift scripts/tests/bar-follow/main.swift 2>&1 || exit 1
"$out"
