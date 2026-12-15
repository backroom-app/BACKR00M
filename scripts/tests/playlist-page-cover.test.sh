#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
detail=$app/Views/Album/AlbumDetailView.swift
fail=0
art=$(sed -n '/private func artwork(light: Bool)/,/^    }/p' $detail)
print -r -- "$art" | grep -q 'MosaicArtworkView(items: coverItems' || { print "FAIL an opened playlist or Favorites shows one still cover, not the Library tile's moving 1 or 4 covers (owner Dec 15)"; fail=1 }
grep -q 'coverItems: items' $app/Views/Library/SongListPage.swift || { print "FAIL SongListPage.swift opens its page without its songs' moving covers"; fail=1 }
for f in $app/Views/Library/FavoritesView.swift $app/Views/Library/PlaylistsView.swift; do
  grep -q 'SongListPage' $f || { print "FAIL ${f:t} does not open the one song-list page"; fail=1 }
done
grep -q '"Delete Playlist?"' $app/Views/Library/PlaylistsView.swift && { print "FAIL deleting a playlist asks first instead of offering a light Undo (owner Dec 10: no confirmation alerts)"; fail=1 }
(( fail )) && exit 1
print "playlist-page-cover ok"
