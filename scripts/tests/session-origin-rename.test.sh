#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
no() { print -r -- "FAIL $1"; fail=1 }
rec=$app/Backend/History/SessionRecorder.swift
grep -q 'Self.origin(of: list, playlists: PlaylistStore.shared.playlists)' $rec || no "a session's origin is found among the saved playlists"
awk '/watchChanges/,/}/' $rec | grep -q 'origins.invalidateAll()' || no "a playlist renamed or edited while it plays is named as it is now: the origin memo is dropped whenever the playlists change (TODO: Session origin keeps a renamed playlist's old name)"
grep -q 'PlaylistStore.shared.shelf.watchChanges' $rec || no "the recorder hears every playlist change"
exit $fail
