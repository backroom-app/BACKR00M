#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
fail=0
for file in Backend/Artwork/ArtworkDownload.swift Backend/Store/ImageStore.swift Backend/Search/SearchProvider.swift \
  Backend/Artwork/LyricVideoStore.swift Backend/Artwork/LyricVideoRenderer.swift; do
  if [ ! -f "$root/$file" ]; then
    echo "artwork-download-one-path: $file is missing; point this check at where it moved."
    fail=1
  fi
done
logos="$root/Backend/Search/SearchProvider.swift"
if [ -f "$logos" ] && ! grep -q '^enum ArtistLogo ' "$logos"; then
  echo "artwork-download-one-path: enum ArtistLogo is not in Backend/Search/SearchProvider.swift; point this check at where it moved."
  fail=1
fi
[ $fail -eq 0 ] || exit 1
fetches=$(awk '
  FNR == 1 { itunes = 0; logo = 0 }
  FILENAME ~ /\/ArtworkDownload\.swift$/ { next }
  FILENAME ~ /\/SearchProvider\.swift$/ {
    if ($0 ~ /^enum ArtistLogo /) logo = 1
    else if ($0 ~ /^}/) logo = 0
    if (!logo) next
  }
  /func [A-Za-z_]/ { itunes = 0 }
  /"https:\/\/itunes\.apple\.com\// { itunes = 1 }
  /URLSession\.shared|URLSession\(/ {
    if (itunes) { itunes = 0; next }
    print FILENAME ":" FNR ": " $0
  }
' "$root"/Backend/Artwork/*.swift "$root/Backend/Store/ImageStore.swift" "$logos")
if [ -n "$fetches" ]; then
  echo "Artwork, cover and artist logo downloads go through ArtworkDownload (2xx only, stops at the byte limit); only an iTunes lookup right after its itunes.apple.com address may use URLSession here:"
  echo "$fetches"
  fail=1
fi
reads=$(awk '
  FNR == 1 { before = "" }
  /Data\(contentsOf:/ {
    check = ($0 ~ /AddressCheck\.isFile\(/) ? $0 : before
    if (check !~ /AddressCheck\.isFile\(/ || check ~ /\|\|/) print FILENAME ":" FNR ": " $0
  }
  { before = $0 }
' "$root"/Backend/Artwork/*.swift)
if [ -n "$reads" ]; then
  echo "Files in Backend/Artwork are read only after AddressCheck.isFile(..., inside: artworkFolder) on the same line or the line before, with no || way around it (so the artwork pass never reads a web address):"
  echo "$reads"
  fail=1
fi
decodes=$(grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|CIImage\(contentsOf:|CIImage\(data:' "$root"/Backend/Artwork/Lyric*.swift)
if [ -n "$decodes" ]; then
  echo "Lock-screen lyric covers decode only through ImageStore.decodeLockScreen / decodeLockScreenFile (never at full size):"
  echo "$decodes"
  fail=1
fi
exit $fail
