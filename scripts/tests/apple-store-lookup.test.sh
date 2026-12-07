#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
out=$tmpdir/apple-store-lookup-test
for file in $app/Backend/Search/AppleStoreLookup.swift $app/Backend/Store/Store.swift; do
  sed -E 's/^import (os|CryptoKit)$/#if canImport(\1)\nimport \1\n#endif/' $file > $tmpdir/${file:t}
done
locked=()
print -r -- 'import os' > $tmpdir/probe.swift
swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1 && locked=($app/Backend/Store/Locked.swift)
swiftc -swift-version 6 -o "$out" \
  $tmpdir/AppleStoreLookup.swift $tmpdir/Store.swift $app/Backend/Support/Hex.swift $app/Backend/Store/StoreDisk.swift $locked $app/Backend/Store/LRUCache.swift \
  $app/Backend/Support/Work.swift $app/Backend/Support/WorkActivity.swift $app/Backend/Support/SafeLog.swift \
  scripts/tests/apple-store-lookup/shims.swift scripts/tests/apple-store-lookup/main.swift >$tmpdir/build.log 2>&1 || { grep -m5 'error:' $tmpdir/build.log; exit 1 }
"$out" "$tmpdir/cache"
