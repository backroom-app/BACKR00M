#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
src=$app/Views/Library/PlaylistsView.swift
swift_alerts=$(grep -rnE '\.alert\("New Playlist"' $app --include='*.swift' | grep -v '/MCUI/')
[[ -z $swift_alerts ]] || { print -r -- "New Playlist is the one system alert in AddToPlaylist, not a second SwiftUI alert:"; print -r -- "$swift_alerts"; fail=1 }
named=$(grep -rnE 'UIAlertController\(title: "New Playlist"' $app --include='*.swift' | grep -v '/MCUI/')
[[ $(print -r -- "$named" | grep -c .) -eq 1 && $named == $src:* ]] || { print -r -- "New Playlist is one system alert, made only in AddToPlaylist ($src):"; print -r -- "$named"; fail=1 }
grep -qE 'static func presentNew\(\)' $src || { print -r -- "AddToPlaylist.presentNew() is missing from $src"; fail=1 }
for f in $app/Views/Library/LibraryView.swift $app/Views/Library/LibraryHome.swift; do
  grep -q 'AddToPlaylist.presentNew()' $f || { print -r -- "$f: New Playlist must open AddToPlaylist.presentNew()"; fail=1 }
done
shared=$(awk '/^enum AddToPlaylist/ {on=1} on {print} on && /^}/ {exit}' $src)
[[ $shared == *'addTextField'* ]] || { print -r -- "The New Playlist alert has a name field"; fail=1 }
[[ $shared == *'"Cancel"'* && $shared == *'"Create"'* ]] || { print -r -- "The New Playlist alert has Cancel and Create"; fail=1 }
new=$(print -r -- "$shared" | awk '/static func presentNew\(\)/ {on=1} on {print} on && /^    }/ {exit}')
[[ $new == *'askName('* && $new != *'HostedSheet'* ]] || { print -r -- "presentNew() shows the New Playlist alert, never a sheet"; fail=1 }
pick=$(print -r -- "$shared" | awk '/static func present\(/ {on=1} on {print} on && /^    }/ {exit}')
[[ $pick == *'playlistIDs.isEmpty'* && $pick == *'askName('* && $pick == *'HostedSheet.present(AddToPlaylistSheet'* ]] || { print -r -- "With no playlists, Add to Playlist goes straight to the New Playlist alert; otherwise it opens the half sheet"; fail=1 }
sheet=$(awk '/^struct AddToPlaylistSheet/ {on=1} on {print} on && /^}/ {exit}' $src)
[[ $sheet == *'TopBarButton(systemName: "plus", label: "New Playlist")'* && $sheet == *'AddToPlaylist.askName('* ]] || { print -r -- "Add to Playlist's + in the top bar shows the New Playlist alert"; fail=1 }
[[ $sheet != *'TextField('* && $sheet != *'.focused('* && $sheet != *'naming'* ]] || { print -r -- "Add to Playlist opens with no keyboard: no name field in the sheet"; fail=1 }
[[ $sheet == *'.fittedSheetHeights()'* ]] || { print -r -- "Add to Playlist opens at its content's height (half at most while it has more to show)"; fail=1 }
exit $fail
