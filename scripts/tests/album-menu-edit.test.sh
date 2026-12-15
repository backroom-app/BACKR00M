#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
menu=$(sed -n '/^struct LocalAlbumMenu/,/^}/p' $app/Views/Album/AlbumActionMenu.swift)
print -r -- "$menu" | grep -q 'AlbumEditOpen.open(album)' || { print "FAIL holding a library album offers no Edit (owner: Album Edit button in the album context menu)"; exit 1 }
grep -q 'AlbumEditOpen.take(currentAlbum.id)' $app/Views/Album/LocalAlbumView.swift || { print "FAIL Edit from the album menu opens the album page without its Edit panel"; exit 1 }
grep -q 'if AlbumEditOpen.take(currentAlbum.id) { openEditPanel(currentAlbum) }' $app/Views/Album/LocalAlbumView.swift || { print "FAIL the album page takes the Edit request without opening the Edit panel"; exit 1 }
print "album-menu-edit ok"
