#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/apple-store-lookup-test
src=AppleMusicReplica/Backend
swiftc -swift-version 6 -o "$out" \
  $src/Search/AppleStoreLookup.swift $src/Store/Store.swift $src/Store/StoreDisk.swift $src/Store/Locked.swift $src/LRUCache.swift \
  $src/Support/Work.swift $src/Support/WorkActivity.swift scripts/tests/apple-store-lookup/main.swift 2>&1 || exit 1
"$out" "$tmpdir/cache"
