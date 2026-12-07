#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
fail=0
loaders=$(ls "$root"/Backend/Artwork/*.swift "$root"/Backend/Store/ImageStore.swift 2>/dev/null)
fetches=$([ -z "$loaders" ] || awk '
  FNR == 1 { fn = "" }
  match($0, /func [A-Za-z_][A-Za-z0-9_]*/) { fn = substr($0, RSTART + 5, RLENGTH - 5) }
  FILENAME ~ /\/ArtworkDownload\.swift$/ { next }
  FILENAME ~ /\/AnimatedArtworkService\.swift$/ && fn == "resolveAppleAlbumID" { next }
  /URLSession\.shared\.(data|bytes|download|dataTask|downloadTask)\(/ { print FILENAME ":" FNR ": " $0 }
' $loaders)
if [ -n "$fetches" ]; then
  echo "Artwork and cover downloads go through ArtworkDownload.data(for:limit:) (2xx only, stops at the byte limit):"
  echo "$fetches"
  fail=1
fi
lyric=$(ls "$root"/Backend/Artwork/Lyric*.swift 2>/dev/null)
decodes=$([ -z "$lyric" ] || grep -nE 'CGImageSourceCreateImageAtIndex\(|UIImage\(contentsOfFile:|UIImage\(data:|CIImage\(contentsOf:|CIImage\(data:' $lyric)
if [ -n "$decodes" ]; then
  echo "Lock-screen lyric covers decode only through ImageStore.decode / decodeFile at ArtworkLimits.lockScreenPixels (never at full size):"
  echo "$decodes"
  fail=1
fi
exit $fail
