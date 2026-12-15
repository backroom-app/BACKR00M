#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
grep -q 'AddressCheck.isAppleMusicPage(url)' Backroom/Backend/Search/CatalogProviders.swift || { echo "FAIL page cards keep links that only start with music.apple.com"; fail=1 }
for f in Backroom/Views/Search/SearchView*.swift Backroom/Views/Artist/OnlineArtistView*.swift Backroom/Views/Artist/AppleSeeAllViews.swift; do
  unchecked=$(awk '/[^A-Za-z]Link\(destination: url\)/ && prev !~ /AddressCheck\.isAppleMusicPage\(url\)/ { print FILENAME ":" FNR } { prev = $0 }' $f)
  [[ -n $unchecked ]] && { echo "FAIL a link opens an address that isn't checked to be music.apple.com: $unchecked"; fail=1 }
done
exit $fail
