#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
view=$probe_root/Backroom/Views/Library/LibraryView.swift
core=$probe_root/Backroom/Core/Library/LibraryEmpty.swift
hint=$(awk '/private var emptyAlbumsHint/ {on=1} on {print} on && /^    }/ {exit}' $view)
[[ -n $hint ]] || { print -r -- "FAIL: emptyAlbumsHint is missing from $view"; exit 1 }
[[ $hint != *'New Playlist'* && $hint != *'presentNew'* ]] || { print -r -- "FAIL: the empty Library shows no New Playlist button (owner, Dec 16)"; fail=1 }
[[ $hint == *'"Import Audio"'* && $hint == *'"Import Library"'* ]] || { print -r -- "FAIL: the empty Library shows Import Audio and Import Library"; fail=1 }
[[ -f $core ]] && grep -q 'enum LibraryEmpty' $core || { print -r -- "FAIL: the empty rule lives in Core ($core, LibraryEmpty)"; fail=1 }
scroll=$(awk '/private var libraryScroll/ {on=1} on {print} on && /^    }/ {exit}' $view)
[[ $scroll == *'LibraryEmpty.shows('* ]] || { print -r -- "FAIL: Library decides empty only through LibraryEmpty.shows, never albums alone"; fail=1 }
for read in 'LibraryState.shared.isLoaded' 'LibraryState.shared.albumIDs.count' 'LibraryState.shared.playlistIDs.count' 'LibraryState.shared.favorites.count'; do
  [[ $scroll == *"$read"* ]] || { print -r -- "FAIL: the empty check reads $read (observed, so it changes live)"; fail=1 }
done
[[ $scroll != *'albumIDs.isEmpty'* ]] || { print -r -- "FAIL: a library with playlists but no songs is not empty: no albumIDs.isEmpty check"; fail=1 }
exit $fail
