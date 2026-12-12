#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
panel=$(awk '/^struct AlbumEditPanel/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumEditPanel.swift)
[[ $panel == *AlbumMergerView* || $panel == *'"Merge"'* ]] && { print "Merge Albums lives on its own button, not in the album Edit panel (owner, Dec 12)"; fail=1 }
grep -q 'AlbumMergerSheet(' Backroom/Views/Album/LocalAlbumView.swift || { print "the album page keeps its own Merge button (AlbumMergerSheet)"; fail=1 }
exit $fail
