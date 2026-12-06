#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/apple-store-lookup-test
swiftc -swift-version 6 -o "$out" \
  AppleMusicReplica/Backend/Search/AppleStoreLookup.swift AppleMusicReplica/Backend/Store/Store.swift AppleMusicReplica/Backend/Support/Hex.swift AppleMusicReplica/Backend/Store/StoreDisk.swift AppleMusicReplica/Backend/Store/Locked.swift AppleMusicReplica/Backend/Store/LRUCache.swift \
  AppleMusicReplica/Backend/Support/Work.swift AppleMusicReplica/Backend/Support/WorkActivity.swift scripts/tests/apple-store-lookup/main.swift 2>&1 || exit 1
"$out" "$tmpdir/cache"
