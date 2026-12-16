#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
file=$probe_root/Backroom/Views/Album/AlbumDetailView+SongList.swift
list=$(sed -n '/var songList: some View {/,/^    }/p' $file)
[[ -n $list ]] || { print "FAIL: AlbumDetailView.songList is gone"; exit 1 }
fail=0
print -r -- "$list" | grep -qF '.ignoresSafeArea(.container, edges: .bottom)' || { print "FAIL: the album and playlist list takes the bottom safe area, so the music bar appearing when a song starts lays the page out again and the header art moves (owner, Dec 16): the list ignores the bottom container safe area"; fail=1 }
print -r -- "$list" | grep -qF '.contentMargins(.bottom, Design.Album.listBottomRoom, for: .scrollContent)' || { print "FAIL: with the bottom safe area ignored, the list keeps one fixed room under its last row for the tab bar and the music bar (Design.Album.listBottomRoom), the same whether a song plays or not"; fail=1 }
exit $fail
