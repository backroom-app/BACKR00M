#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
add=$(sed -n '/private func addAlbumToLibrary()/,/^    }/p' $app/Views/Album/AlbumDetailView.swift)
[[ -n $add ]] || { print "FAIL addAlbumToLibrary is gone from the album page"; exit 1 }
print -r -- "$add" | grep -q 'Toast.show("Added' || { print "FAIL tapping + on an album says nothing, so it is not clear what it did (owner: what does the plus in album view do?)"; exit 1 }
print "album-plus-says ok"
