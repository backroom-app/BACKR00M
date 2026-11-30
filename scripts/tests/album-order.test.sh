#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/album-order-test
swiftc -o "$out" AppleMusicReplica/Backend/Library/AlbumOrder.swift scripts/tests/album-order/main.swift 2>&1 || exit 1
"$out"
