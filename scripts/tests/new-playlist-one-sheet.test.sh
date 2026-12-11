#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
src=$app/Views/Library/PlaylistsView.swift
alerts=$(grep -rnE '\.alert\("New Playlist"' $app --include='*.swift' | grep -v '/MCUI/')
[[ -z $alerts ]] || { print -r -- "New Playlist names the playlist in the same half sheet (AddToPlaylist.presentNew), never in a second pop-up:"; print -r -- "$alerts"; fail=1 }
grep -qE 'static func presentNew\(\)' $src || { print -r -- "AddToPlaylist.presentNew() is missing from $src"; fail=1 }
for f in $app/Views/Library/LibraryView.swift $src; do
  grep -q 'AddToPlaylist.presentNew()' $f || { print -r -- "$f: New Playlist must open AddToPlaylist.presentNew()"; fail=1 }
done
sheet=$(awk '/^struct AddToPlaylistSheet/ {on=1} on {print} on && /^}/ {exit}' $src)
[[ $sheet == *'TopBarButton(systemName: "plus", label: "New Playlist")'* ]] || { print -r -- "Add to Playlist's top bar has a + button for a new playlist"; fail=1 }
[[ $sheet != *'Label("New"'* && $sheet != *'Button("New Playlist"'* ]] || { print -r -- "Add to Playlist's + makes the playlist in one tap: no \"New\" menu"; fail=1 }
[[ $sheet == *'.onSubmit('* && $sheet == *'.focused('* ]] || { print -r -- "Add to Playlist names the new playlist in a focused field in the sheet, and Return makes it"; fail=1 }
exit $fail
