#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
page=$probe_root/Backroom/Views/Library/SongListPage.swift
favorites=$(cat Backroom/Views/Library/FavoritesView.swift)
playlist=$(awk '/^struct PlaylistDetailView/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/PlaylistsView.swift)
for name in Favorites Playlist; do
  if [[ $name == Favorites ]]; then text=$favorites; else text=$playlist; fi
  [[ $text == *'SongListPage('* && $text != *'AlbumDetailView('* ]] || { print -r -- "$name opens through SongListPage, never its own AlbumDetailView (one page for every song list)"; fail=1 }
done
if [[ -f $page ]]; then
  call=$(awk '/AlbumDetailView\(/ {on=1} on {print} on && /^ *\)$/ {exit}' $page)
  for arg in onShareAlbum: menuActions: onShowSongInfo: onAddSongToPlaylist: coverItems: marksFavorites:; do
    [[ $call == *$arg* ]] || { print -r -- "SongListPage hands AlbumDetailView $arg (share, the ••• menu, Track Info, Add to Playlist, the tile's cover, row stars)"; fail=1 }
  done
  for arg in onDownloadAlbum: onCancelAlbumDownload:; do
    [[ $call == *$arg* ]] || { print -r -- "SongListPage hands AlbumDetailView $arg, so the header is the album's row (shuffle circle, Play, download circle) and the shuffle flies into the top bar on the album's dock flight (owner, Dec 16)"; fail=1 }
  done
  for own in ActionWheel AlbumActionRow AlbumDockFlight dockedWheelItems flightSlots ToolbarItem CircleActionButton ActionPill; do
    [[ $(cat $page) != *$own* ]] || { print -r -- "SongListPage draws no header buttons or dock of its own ($own): the album page's code does it"; fail=1 }
  done
  [[ $(cat $page) == *'ListBackdrop.showsPlaying('*'PlayOrigin.shared.current'* && $call == *'playingBackdrop:'* ]] || { print -r -- "SongListPage shows the playing song's art behind the list only through ListBackdrop.showsPlaying with where playback started (PlayOrigin), handed to AlbumDetailView as playingBackdrop"; fail=1 }
  for start in 'StartPlayback.album(items, shuffled: false, from: listKey)' 'StartPlayback.album(items, shuffled: true, from: listKey)' 'StartPlayback.song(items[index], in: items, from: listKey)'; do
    [[ $(cat $page) == *$start* ]] || { print -r -- "SongListPage starts playback with its list key ($start), so the page knows it started the queue"; fail=1 }
  done
  [[ $(cat $page) == *'TrackInfoPopoverView('* ]] || { print -r -- "SongListPage opens Track Info (TrackInfoPopoverView) from a song's menu"; fail=1 }
  [[ $(cat $page) == *'ShareText.'* ]] || { print -r -- "SongListPage shares through ShareText"; fail=1 }
else
  print -r -- "Backroom/Views/Library/SongListPage.swift holds the one song-list page (Favorites and playlists)"; fail=1
fi
[[ $favorites == *'marksFavorites: false'* ]] || { print -r -- "Favorites hides the per-row favorite star (every row is a favorite)"; fail=1 }
accessory=$(awk '/^struct RowDownloadAccessory/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumRowDownloads.swift)
[[ $accessory == *'if marksFavorite'*'RowFavoriteMark('* ]] || { print -r -- "Album rows draw the favorite star only when the page marks favorites (RowDownloadAccessory.marksFavorite)"; fail=1 }
artwork=$(awk '/func artwork\(light: Bool\)/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Views/Album/AlbumDetailView+Header.swift)
first=$(print -r -- "$artwork" | grep -nE 'if light|coverItems' | head -1)
[[ $first == *coverItems* ]] || { print -r -- "The album header shows a list's grid cover (coverItems) from the first frame, the same picture as its Library tile"; fail=1 }
mosaic=$(awk '/^struct MosaicArtworkView/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/PlaylistsView.swift)
[[ $mosaic == *'SongCover.mosaic('* ]] || { print -r -- "The grid cover picks its covers through SongCover.mosaic (one cover per album, never the same art twice)"; fail=1 }
tile=$(awk '/^struct LibraryFavoritesTile/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/LibraryHome.swift)
[[ $tile == *'MosaicArtworkView('* ]] || { print -r -- "The Favorites tile on the Library home is the grid cover (MosaicArtworkView)"; fail=1 }
songrow=$(awk '/^struct SongRow/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Album/AlbumSongRow.swift)
[[ $songrow == *'HStack(alignment: song.coverInRow ? .center : .top'* && $songrow == *'alignment: song.coverInRow ? .center : .top)'* ]] || { print -r -- "A song row with its cover (playlists, Favorites) centers the art, title and artists in the row like the ••• beside them (owner, Dec 16)"; fail=1 }
[[ $fail -eq 0 ]] && print -r -- "ok   Favorites and playlists open one song-list page: share, ••• menu, Track Info, the tile's grid cover, cover rows centered, the album's header row and dock flight"
exit $fail
