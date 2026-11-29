#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/bar-follow-test
swiftc -o "$out" AppleMusicReplica/Views/BarFollow.swift scripts/tests/bar-follow/main.swift 2>&1 || exit 1
"$out"
