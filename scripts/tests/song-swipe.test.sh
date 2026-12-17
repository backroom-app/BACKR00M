#!/bin/zsh
cd "${0:A:h}/../.."
check=scripts/tests/song-swipe/check.py
app=$PWD/Backroom
python3 -I $check Backroom || { print "FAIL song-swipe: song rows swipe left to add to the queue and right to delete"; exit 1 }
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
plant() {
  rm -rf $tmpdir/root && mkdir -p $tmpdir/root && cp -R $app/Views $tmpdir/root/
  eval "$1"
  if python3 -I $check $tmpdir/root >/dev/null; then print -r -- "FAIL song-swipe: planted bug passed: $2"; exit 1; fi
}
chrome=$tmpdir/root/Views/Shared/ToolbarChrome.swift
plant "sed -i.bak 's/swipeActions(edge: \.leading/swipeActions(edge: .TMP/; s/swipeActions(edge: \.trailing/swipeActions(edge: .leading/; s/swipeActions(edge: \.TMP/swipeActions(edge: .trailing/' $chrome && rm -f $chrome.bak" "song swipe edges swapped"
plant "sed -i.bak 's/\.songSwipeActions(/.deleteSwipeAction(/' $tmpdir/root/Views/Album/AlbumDetailView+Row.swift && rm -f $tmpdir/root/Views/Album/AlbumDetailView+Row.swift.bak" "album song rows back on deleteSwipeAction"
plant "sed -i.bak 's/\.songSwipeActions(/.iconSwipeAction(/' $tmpdir/root/Views/History/HistorySongSection.swift && rm -f $tmpdir/root/Views/History/HistorySongSection.swift.bak" "history song rows back on iconSwipeAction"
plant "print 'struct S { var body: some View { Text(\"x\").deleteSwipeAction { } } }' > $tmpdir/root/Views/Shared/NewSongList.swift" "a new list swiping with deleteSwipeAction"
plant "print 'let x = -deleteRevealWidth' >> $tmpdir/root/Views/NowPlaying/UpNextList.swift" "Up Next revealing its delete on a left swipe"
plant "sed -i.bak 's/SongSwipe\.deleteOpens(/opens(/' $tmpdir/root/Views/NowPlaying/UpNextList.swift && rm -f $tmpdir/root/Views/NowPlaying/UpNextList.swift.bak" "Up Next deciding its own open"
print "song-swipe: ok"
