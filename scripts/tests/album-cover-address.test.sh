#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/album-cover-address-test
cover=$tmpdir/album-cover.swift
pick() {
  awk -v name="$1" '
    $0 ~ "static func " name "\\(" { copying = 1 }
    copying { print }
    copying && /^    }$/ { copying = 0 }
  ' $2
}
{
  print -r -- 'import Foundation'
  print -r -- 'enum AppleSearchRanking {'
  pick ogImage AppleMusicReplica/Backend/Search/AppleSearchRanking.swift
  print -r -- '}'
  print -r -- 'enum Cover {'
  pick pageArtwork AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift
  print -r -- '}'
} > $cover
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift $cover scripts/tests/album-cover-address/main.swift 2>&1 || exit 1
"$out" || fail=1
app=$PWD/AppleMusicReplica
facts=$app/Backend/Search/AlbumFactsStore.swift
grep -q 'AddressCheck.isAppleArtwork(remote)' $facts || { echo "FAIL a saved album cover address is fetched without checking it is Apple's artwork host"; fail=1 }
grep -qF 'let data = await ArtworkStore.fetchRemoteArtwork(from: remote)' $facts || { echo "FAIL an album cover is saved without the shared size and picture check"; fail=1 }
grep -qF 'ImageStore.savableCover(data)' $app/Backend/Artwork/ArtworkStore.swift || { echo "FAIL an album cover is saved without the shared size and picture check"; fail=1 }
grep -q 'scheme == "https" || scheme == "http"' AppleMusicReplica/Backend/Artwork/ArtworkStore.swift || { echo "FAIL remote artwork fetch reads file addresses"; fail=1 }
exit $fail
