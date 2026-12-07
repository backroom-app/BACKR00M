#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artist-logo-file-test
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift scripts/tests/artist-logo-file/main.swift 2>&1 || exit 1
"$out" || fail=1
app=$PWD/AppleMusicReplica
logo=$app/Backend/Search/SearchProvider.swift
grep -q 'appendingPathComponent("\\(artistID.fileName).png")' $logo || { echo "FAIL artist logo files are not named from a hash of the artist id"; fail=1 }
grep -q 'appendingPathComponent("\\(artistID).png")' $logo && { echo "FAIL an artist logo file is named from the raw artist id"; fail=1 }
grep -q 'AddressCheck.isAppleArtwork(template)' $logo || { echo "FAIL the logo template's host is not checked"; fail=1 }
grep -q 'AddressCheck.isAppleArtwork(url)' $logo || { echo "FAIL the filled logo address is not checked again"; fail=1 }
grep -q 'AddressCheck.isStoreID(id)' AppleMusicReplica/Backend/Search/AppleSearchRanking.swift || { echo "FAIL search results keep any store id a page sends"; fail=1 }
grep -rq 'storeID ?? card.title' AppleMusicReplica/Views && { echo "FAIL a card title is used as an artist id"; fail=1 }
exit $fail
