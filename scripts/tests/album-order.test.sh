#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/album-order-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/AlbumOrder.swift scripts/tests/album-order/main.swift 2>&1 || exit 1
"$out"
