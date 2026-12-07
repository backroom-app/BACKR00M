#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artwork-file-inside-test
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift scripts/tests/artwork-file-inside/main.swift 2>&1 || exit 1
"$out" "$tmpdir/container" || fail=1
grep -q 'AddressCheck.isFile(legacy, inside: artworkFolder)' AppleMusicReplica/Backend/Artwork/ArtworkStore.swift || { echo "FAIL the artwork pass copies any file a cover address names into the Artwork folder"; fail=1 }
pass=$(awk '/static func reconcileArtwork\(/ { on = 1 } on { print } on && /^    }$/ { exit }' AppleMusicReplica/Backend/Artwork/ArtworkStore.swift)
read=$(print -r -- "$pass" | grep -B1 -F 'Data(contentsOf: legacy)' | head -1)
if [[ -z $read || $read != *'AddressCheck.isFile(legacy, inside: artworkFolder),'* || $read == *'||'* ]]; then
  echo "FAIL the artwork pass downloads a cover's web address (no timeout, no size limit) on every Library scan"; fail=1
fi
print -r -- "$pass" | grep -qF 'if targetURL == nil, entry.item.artworkURL?.isFileURL == false { continue }' || { echo "FAIL the artwork pass drops a song's web cover address before it is saved as a file"; fail=1 }
ident=$(awk '/static func slotIdentity\(/ { on = 1 } on { print } on && /^    }$/ { exit }' AppleMusicReplica/Backend/Artwork/ArtworkStore.swift)
print -r -- "$ident" | grep -qF 'guard url.isFileURL, ' || { echo "FAIL the artwork pass reads a web cover address as a saved cover (cover_600_600.jpg becomes cover id 600, a fake candidate and a fake original cover)"; fail=1 }
exit $fail
