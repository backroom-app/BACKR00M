#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/song-menu-one-path
fail=0
out=$(SONG_MENU_BASELINE=$dir/empty.baseline scripts/song-menu-one-path.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(SONG_MENU_BASELINE=$dir/empty.baseline scripts/song-menu-one-path.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]] || ! print -r -- "$out" | grep -q OwnMenu.swift; then print -r -- "a song's own Add to Playlist / Share menu passed the guard"; fail=1; fi
out=$(scripts/song-menu-one-path.sh 2>&1) || { print -r -- "$out"; fail=1 }
for f in Backroom/Views/Search/SearchView+ResultsList.swift Backroom/Views/Artist/OnlineArtistView+TopSongs.swift Backroom/Views/Artist/AppleSeeAllViews.swift \
         Backroom/Views/Library/LibraryHome.swift Backroom/Views/Library/LibraryListsView.swift; do
  grep -q '\.songMenu(' $f || { print -r -- "FAIL $f: holding a song row shows the shared song menu (.songMenu)"; fail=1 }
done
grep -qE 'SongMenu|songMenu' Backroom/Views/Social/SocialProfile.swift || { print -r -- "FAIL holding a profile favorite shows the song menu like Search results"; fail=1 }
exit $fail
