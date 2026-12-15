#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
menu=$(sed -n '/^struct ArtistMenu/,/^}/p' Backroom/Views/Library/LibraryPins.swift)
print -r -- "$menu" | grep -q 'ArtistMenuPlace\|\.place\.songs\|place.songs' || { print "ArtistMenu doesn't pick its songs through ArtistMenuPlace"; fail=1 }
print -r -- "$menu" | grep -q 'TrackerSongs.playable' || { print "ArtistMenu has no tracker song source"; fail=1 }
grep -q 'ArtistMenu(name: item.title, from: .search)' Backroom/Views/Search/SearchView+Rows.swift || { print "Search's artist menu doesn't say it is Search"; fail=1 }
grep -q 'ArtistMenu(name: artist.baseName, from: .tracker' Backroom/Views/Trackers/HomeExploreView.swift || { print "Trackers' artist menu doesn't play the tracker"; fail=1 }
exit $fail
