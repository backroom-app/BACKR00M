#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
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
  pick ogImage Backroom/Backend/Search/AppleSearchRanking.swift
  print -r -- '}'
  print -r -- 'enum Cover {'
  pick pageArtwork Backroom/Backend/Search/AppleSearchSuggestions.swift
  print -r -- '}'
} > $cover
fail=0
swiftc -o "$out" Backroom/Core/Support/AddressCheck.swift $cover scripts/tests/album-cover-address/main.swift 2>&1 || exit 1
"$out" || fail=1
app=$PWD/Backroom
facts=$app/Backend/Search/AlbumFactsStore.swift
grep -q 'AddressCheck.isAppleArtwork(remote)' $facts || { echo "FAIL a saved album cover address is fetched without checking it is Apple's artwork host"; fail=1 }
grep -qF 'let file = await Covers.keep(from: remote, album: Covers.albumKey(title: title, artist: artist), disc: 1)' $facts || { echo "FAIL an album cover is saved without the shared size and picture check"; fail=1 }
grep -qF 'guard let data = await ArtworkStore.fetchRemoteArtwork(from: remote), !data.isEmpty else { return nil }' $app/Backend/Artwork/Covers.swift || { echo "FAIL an album cover is saved without the shared size and picture check"; fail=1 }
grep -qF 'ImageStore.savableCover(data)' $app/Backend/Artwork/ArtworkStore.swift || { echo "FAIL an album cover is saved without the shared size and picture check"; fail=1 }
grep -q 'scheme == "https" || scheme == "http"' Backroom/Backend/Artwork/ArtworkStore.swift || { echo "FAIL remote artwork fetch reads file addresses"; fail=1 }
exit $fail
