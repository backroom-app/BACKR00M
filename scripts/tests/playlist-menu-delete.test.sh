#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0
pins=$probe_root/Backroom/Views/Library/LibraryPins.swift
lists=$probe_root/Backroom/Views/Library/PlaylistsView.swift
albummenu="$probe_root/Backroom/Views/Album/AlbumDetailView+AlbumMenu.swift"
histfile=$probe_root/Backroom/Backend/History/HistoryStore.swift
menu=$(awk '/^struct PlaylistMenu/ {on=1} on {print} on && /^}/ {exit}' $pins)
[[ -n $menu ]] || { print -r -- "FAIL: PlaylistMenu is missing from $pins"; exit 1 }
[[ $menu == *'PlaylistActions.askRename('* && $menu == *'"Rename"'* ]] || { print -r -- "FAIL: holding a playlist offers Rename (PlaylistActions.askRename)"; fail=1 }
[[ $menu == *'Button(role: .destructive)'*'PlaylistActions.delete('* ]] || { print -r -- "FAIL: holding a playlist offers Delete Playlist as a destructive item (PlaylistActions.delete)"; fail=1 }
[[ $menu == *'DestructiveMenuLabel("Delete Playlist"'* ]] || { print -r -- "FAIL: the menu's Delete Playlist is drawn red with its red trash (DestructiveMenuLabel)"; fail=1 }
actions=$(awk '/^enum PlaylistActions/ {on=1} on {print} on && /^}/ {exit}' $lists)
[[ $actions == *'.playlistDeleted(id:'* ]] || { print -r -- "FAIL: PlaylistActions.delete deletes through LibraryState.apply(.playlistDeleted)"; fail=1 }
[[ $actions == *'.playlistRenamed(id:'* && $actions == *'UIAlertController(title: "Rename Playlist"'* ]] || { print -r -- "FAIL: PlaylistActions.askRename shows the Rename Playlist alert and renames through .playlistRenamed"; fail=1 }
detail=$(awk '/^struct PlaylistDetailView/ {on=1} on {print} on && /^}/ {exit}' $lists)
[[ $detail == *'PlaylistActions.delete('* && $detail == *'PlaylistActions.askRename('* ]] || { print -r -- "FAIL: the playlist page's ••• renames and deletes through the same PlaylistActions"; fail=1 }
[[ $detail != *'.playlistDeleted('* && $detail != *'.alert("Rename Playlist"'* ]] || { print -r -- "FAIL: the playlist page keeps no second delete or rename path"; fail=1 }
[[ $detail == *'title: "Delete Playlist", icon: "trash", role: .destructive'* ]] || { print -r -- "FAIL: the playlist page's Delete Playlist has the destructive role and the trash icon"; fail=1 }
loop=$(awk '/ForEach\(menuActions.filter/ {on=1} on {print} on && /^        }$/ {exit}' $albummenu)
[[ $loop == *'role == .destructive'*'DestructiveMenuLabel('* ]] || { print -r -- "FAIL: a destructive ••• action is drawn red with a red icon (DestructiveMenuLabel), not the white menu icon"; fail=1 }
undo=$(awk '/private static func offersUndo/ {on=1} on {print} on && /^    }/ {exit}' $histfile)
[[ $undo == *'case .delete'*'true'* ]] || { print -r -- "FAIL: deleting a playlist offers the Undo toast (HistoryStore.offersUndo .delete)"; fail=1 }
exit $fail
