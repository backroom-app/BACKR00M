#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/apple-music-link-test
fail=0
swiftc -o "$out" AppleMusicReplica/Backend/Support/AddressCheck.swift scripts/tests/apple-music-link/main.swift 2>&1 || exit 1
"$out" || fail=1
grep -q 'AddressCheck.isAppleMusicPage(url)' AppleMusicReplica/Backend/Search/CatalogProviders.swift || { echo "FAIL page cards keep links that only start with music.apple.com"; fail=1 }
for f in AppleMusicReplica/Views/Search/SearchView.swift AppleMusicReplica/Views/Artist/OnlineArtistView.swift AppleMusicReplica/Views/Artist/AppleSeeAllViews.swift; do
  unchecked=$(awk '/[^A-Za-z]Link\(destination: url\)/ && prev !~ /AddressCheck\.isAppleMusicPage\(url\)/ { print FILENAME ":" FNR } { prev = $0 }' $f)
  [[ -n $unchecked ]] && { echo "FAIL a link opens an address that isn't checked to be music.apple.com: $unchecked"; fail=1 }
done
exit $fail
