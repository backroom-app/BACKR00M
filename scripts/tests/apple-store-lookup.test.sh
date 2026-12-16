#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
source scripts/tests/lib/swift-crypto-build.sh
out=$tmpdir/apple-store-lookup-test
for file in $app/Backend/Search/AppleStoreLookup.swift; do
  sed -E 's/^import (os|CryptoKit)$/#if canImport(\1)\nimport \1\n#endif/' $file > $tmpdir/${file:t}
done
locked=()
print -r -- 'import os' > $tmpdir/probe.swift
swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1 && locked=($app/Backend/Work/Locked.swift)
swift_crypto_build "$out" 6 \
  $tmpdir/AppleStoreLookup.swift $app/Backend/Store/Cache.swift $app/Core/Shared/StoreLookup.swift $app/Core/Shared/Hashing.swift $app/Core/Shared/Hex.swift $app/Backend/Store/StoreDisk.swift $locked $app/Core/Shared/LRUCache.swift \
  $app/Backend/Work/Work.swift $app/Core/Work/Newest.swift $app/Backend/Support/WorkActivity.swift $app/Core/Support/ActivityItem.swift $app/Core/Support/SafeLog.swift \
  scripts/tests/apple-store-lookup/shims.swift scripts/tests/apple-store-lookup/main.swift >$tmpdir/build.log 2>&1 || { grep -m5 'error:' $tmpdir/build.log; exit 1 }
"$out" "$tmpdir/cache"
