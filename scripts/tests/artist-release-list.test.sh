#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
view=$(sed -n '/^struct LocalArtistCatalogView/,/^}/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
print -r -- "$view" | grep -q 'ArtistReleaseList.merged' || { print "the artist See All lists only library albums (owner, Dec 11: library and Apple)"; fail=1 }
grep -q 'LocalArtistCatalogView(artistName: artist.name, start: seeAll, apple:' Backroom/Views/Artist/OnlineArtistView+Header.swift || { print "the artist page's See All doesn't hand over Apple's albums"; fail=1 }
exit $fail
