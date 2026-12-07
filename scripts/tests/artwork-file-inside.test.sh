#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artwork-file-inside-test
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift scripts/tests/artwork-file-inside/main.swift 2>&1 || exit 1
"$out" "$tmpdir/container" || fail=1
grep -q 'AddressCheck.isFile(legacy, inside: artworkFolder)' AppleMusicReplica/Backend/Artwork/ArtworkStore.swift || { echo "FAIL the artwork pass copies any file a cover address names into the Artwork folder"; fail=1 }
exit $fail
