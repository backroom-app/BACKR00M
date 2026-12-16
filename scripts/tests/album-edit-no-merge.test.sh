#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
panel=$(awk '/^struct AlbumEditPanel/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Album/AlbumEditPanel.swift)
[[ $panel == *AlbumMergerView* || $panel == *'"Merge"'* ]] && { print "Merge Albums lives on its own button, not in the album Edit panel (owner, Dec 12)"; fail=1 }
hits=$(grep -n 'arrow.triangle.merge\|onMerge\|AlbumMergerSheet' $app/Views/Album/AlbumDetailView*.swift $app/Views/Album/AlbumEditPieces.swift $app/Views/Album/LocalAlbumView.swift)
[[ -z $hits ]] || { print -r -- "the album page offers no Merge (owner, Dec 15: merging moved to Library):"; print -r -- "$hits"; fail=1 }
grep -q 'onMerge: { dragged, into in' $app/Views/Library/LibraryListsView.swift || { print "Library merges an album dropped onto another"; fail=1 }
grep -q 'AlbumMergerView()' $app/Views/QueueTab/QueueFileRows.swift || { print "Merge split albums stays in the Queue tab's file rows"; fail=1 }
exit $fail
