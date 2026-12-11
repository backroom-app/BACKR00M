#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
if ! swiftc -swift-version 6 -o "$tmpdir/artist-song-source" Backroom/Views/Artist/ArtistSongSource.swift \
     scripts/tests/artist-song-source/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the artist song source test does not build:"; grep -m5 'error' $tmpdir/build.log; exit 1
fi
"$tmpdir/artist-song-source" || fail=1
menu=$(sed -n '/^struct ArtistMenu/,/^}/p' Backroom/Views/Library/LibraryPins.swift)
print -r -- "$menu" | grep -q 'ArtistMenuPlace\|\.place\.songs\|place.songs' || { print "ArtistMenu doesn't pick its songs through ArtistMenuPlace"; fail=1 }
print -r -- "$menu" | grep -q 'TrackerSongs.playable' || { print "ArtistMenu has no tracker song source"; fail=1 }
grep -q 'ArtistMenu(name: item.title, from: .search)' Backroom/Views/Search/SearchView.swift || { print "Search's artist menu doesn't say it is Search"; fail=1 }
grep -q 'ArtistMenu(name: artist.baseName, from: .tracker' Backroom/Views/Trackers/HomeExploreView.swift || { print "Trackers' artist menu doesn't play the tracker"; fail=1 }
exit $fail
