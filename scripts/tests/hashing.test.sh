#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
source scripts/tests/lib/swift-crypto-build.sh
out=$tmpdir/hashing-test
swift_crypto_build "$out" 6 Backroom/Core/Shared/Hashing.swift Backroom/Core/Shared/Hex.swift scripts/tests/hashing/main.swift \
  > $tmpdir/build.log 2>&1 || { grep -m5 'error:' $tmpdir/build.log; exit 1 }
"$out" Tests/Fixtures/hash-vectors.tsv
