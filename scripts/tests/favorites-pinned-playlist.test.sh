#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
pick=$(awk '/^enum AddToPlaylist/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/PlaylistsView.swift | awk '/static func present\(/ {on=1} on {print} on && /^    }/ {exit}')
[[ $pick == *'HostedSheet.present(AddToPlaylistSheet'* && $pick != *'askName('* && $pick != *'isEmpty'* ]] || { print -r -- "Add to Playlist always opens the sheet (Favorites is always in it), even with no playlists"; fail=1 }
sheet=$(awk '/^struct AddToPlaylistSheet/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/PlaylistsView.swift)
row=$(print -r -- "$sheet" | awk '/func favoritesRow/ {on=1} on {print} on && /^    }/ {exit}')
[[ -n $row && $row == *'FavoriteSymbol.state('* ]] || { print -r -- "Add to Playlist's Favorites row shows the favorite star (FavoriteSymbol.state)"; fail=1 }
toggle=$(print -r -- "$sheet" | awk '/func toggleFavorites/ {on=1} on {print} on && /^    }/ {exit}')
[[ $toggle == *'.apply(.favorite('* ]] || { print -r -- "Add to Playlist's Favorites row favorites (or unfavorites) through LibraryState.apply(.favorite(...)), like the star"; fail=1 }
body=$(print -r -- "$sheet" | awk '/var body: some View/ {on=1} on {print} on && /^    }/ {exit}')
first=$(print -r -- "$body" | grep -nE 'favoritesRow|ForEach\(filtered' | head -1)
[[ $first == *favoritesRow* ]] || { print -r -- "Favorites is the first row of Add to Playlist"; fail=1 }
grid=$(awk '/^struct PlaylistsView/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Library/PlaylistsView.swift)
gridBody=$(print -r -- "$grid" | awk '/var body: some View/ {on=1} on {print} on && /^    }/ {exit}')
first=$(print -r -- "$gridBody" | grep -nE 'favoritesTile|newPlaylistTile|ForEach\(' | head -1)
[[ $first == *favoritesTile* ]] || { print -r -- "Favorites is the first tile of Playlists"; fail=1 }
tile=$(print -r -- "$grid" | awk '/var favoritesTile/ {on=1} on {print} on && /^    }/ {exit}')
[[ $tile == *'FavoritesView()'* && $tile != *'contextMenu'* && $tile != *'PlaylistMenu'* ]] || { print -r -- "The Favorites tile in Playlists opens FavoritesView and has no menu (no delete, rename or pin)"; fail=1 }
link=$(awk '/func favoritesLink/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Views/Library/LibraryHome.swift)
[[ $link == *'FavoritesView()'* && $link != *'contextMenu'* && $link != *'PlaylistMenu'* && $link != *'pinDrag'* ]] || { print -r -- "The Favorites tile on the Library home opens FavoritesView and has no menu or pin drag"; fail=1 }
section=$(awk '/func playlistsSection/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Views/Library/LibraryHome.swift)
[[ $section == *'LibraryHomeShelves.favorites'* && $section == *'favoritesLink('* ]] || { print -r -- "The Library home Playlists shelf shows the Favorites tile (LibraryHomeShelves.favorites)"; fail=1 }
[[ $fail -eq 0 ]] && print -r -- "ok   Favorites is a pinned playlist: first in Add to Playlist, Playlists and the Library shelf"
exit $fail
