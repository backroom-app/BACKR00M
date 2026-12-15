#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
files=(Backroom/Views/Album/*.swift Backroom/Views/Artist/*.swift Backroom/Core/Album/*.swift Backroom/Core/Artist/*.swift Backroom/Views/Library/LocalArtistCatalogView.swift)
hits=$(grep -n 'ArtistPagePlaceholders\|ArtistPage\.placeholder\|case placeholder(Int)\|Placeholder Album\|Placeholder Song' $files)
[[ -n $hits ]] && { print -r -- "Debug placeholder artist pages are back (owner, Dec 11: they go):"; print -r -- "$hits"; fail=1 }
shells=$(awk 'FNR == 1 { left = 0 }
  /ForEach\(0\.\.<[0-9]+/ { left = 6 }
  left > 0 && /\.fill\(/ && /RoundedRectangle|Color\(hex/ { print FILENAME ":" FNR ":" $0; left = 0 }
  { left-- }' $files)
[[ -n $shells ]] && { print -r -- "An album or artist page draws gray skeleton cards for a section with no data (owner, Dec 11: sections show only with data):"; print -r -- "$shells"; fail=1 }
for title in 'Music Videos' 'Featured On' 'You Might Also Like'; do
  grep -n "catalogRail(title: \"$title\"" Backroom/Views/Album/AlbumDetailView*.swift && { print -r -- "the album page always draws $title"; fail=1 }
done
exit $fail
