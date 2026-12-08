#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/zip-limits-test
swiftc -swift-version 6 -o "$out" AppleMusicReplica/Backend/Library/ZIPDirectory.swift scripts/tests/zip-limits/main.swift 2>&1 || exit 1
fail=0
"$out" || fail=1
grep -q 'DiskSpace.free()' AppleMusicReplica/Backend/Library/LibraryScanner.swift || { echo "FAIL ZIP import checks the phone's free space before unpacking"; fail=1 }
grep -q 'guard writeImported(' AppleMusicReplica/Backend/Library/LibraryScanner.swift || { echo "FAIL ZIP import stops at the first file it cannot save"; fail=1 }
exit $fail
