#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
out=$tmpdir/store-restore-test
fail=0
source scripts/tests/lib/swift-crypto-build.sh
locked=()
print -r -- 'import os' > $tmpdir/probe.swift
swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1 && locked=($app/Backend/Store/Locked.swift)
if swift_crypto_build "$out" 6 \
  $app/Backend/Store/Store.swift $app/Core/Shared/StoreLookup.swift $app/Core/Shared/Hashing.swift $app/Core/Shared/Hex.swift $app/Backend/Store/StoreDisk.swift $locked $app/Backend/Store/LRUCache.swift \
  $app/Backend/Support/Work.swift $app/Core/Work/Newest.swift $app/Backend/Support/WorkActivity.swift \
  scripts/tests/store-restore/shims.swift scripts/tests/store-restore/main.swift >$tmpdir/build.log 2>&1; then
  "$out" "$tmpdir/cache" || fail=1
else
  echo "FAIL the store restore test does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
fi
grep -qF 'if case .notSaved = await files.restoring(key) { notSaved.insert(key) }' $app/Backend/Albums/AlbumQuality.swift \
  || { echo "FAIL the album quality warm-up skips an album for the session when its disk read was only dropped"; fail=1 }
exit $fail
