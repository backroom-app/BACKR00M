#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=$PWD/Backroom
logo=$app/Backend/Search/SearchProvider.swift
grep -q 'misses.mayTry(artistID, now: Date())' $logo || { echo "FAIL a missing artist logo is fetched again on every open"; fail=1 }
grep -q 'appendingPathComponent("ArtistLogos"' $logo && { echo "FAIL artist logos keep their own cache folder"; fail=1 }
grep -q 'appendingPathComponent("\\(artistID).png")' $logo && { echo "FAIL an artist logo file is named from the raw artist id"; fail=1 }
grep -q 'AddressCheck.isAppleArtwork(template)' $logo || { echo "FAIL the logo template's host is not checked"; fail=1 }
grep -q 'AddressCheck.isAppleArtwork(url)' $logo || { echo "FAIL the filled logo address is not checked again"; fail=1 }
grep -q 'AddressCheck.isStoreID(id)' Backroom/Backend/Search/AppleSearchRanking.swift || { echo "FAIL search results keep any store id a page sends"; fail=1 }
grep -rq 'storeID ?? card.title' Backroom/Views Backroom/Core && { echo "FAIL a card title is used as an artist id"; fail=1 }
exit $fail
