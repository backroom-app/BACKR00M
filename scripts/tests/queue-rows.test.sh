#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
need() {
  grep -qF -- "$2" "$1" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  grep -qF -- "$2" "$1" && { print -r -- "FAIL $3"; fail=1 }
}
content=$app/App/ContentView.swift
upnext=$app/Views/NowPlaying/UpNextList.swift
queue=$app/Views/NowPlaying/QueueListView.swift
never $content 'queueSongs.map { popupItem' "the music bar builds a popup item for every song in the queue"
need $content 'LibraryState.shared.barSongs.map { popupItem(for: $0) }' "the music bar does not build its items from the songs around the playing one"
need $queue 'PlaybackRules.barWindow(position: queuePosition, count: queue.count)' "the music bar's songs do not come from PlaybackRules.barWindow"
never $upnext '.onChange(of: upNext)' "Up Next rebuilds and compares every queued song on each redraw"
need $upnext 'PlaybackRules.carriedRows(' "Up Next matches its rows to the queue with a search per song"
never $upnext 'carried.remove(at:' "Up Next matches its rows to the queue with a search per song"
never $queue 'hasUpNext: Bool { !upNext.isEmpty }' "the queue pane rebuilds every queued song to learn if any is left"
out=$tmpdir/queue-rows-test
if ! swiftc -swift-version 6 -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Playback/PlaybackRules.swift $app/Backend/Playback/PlaybackRules+RepeatMode.swift scripts/tests/queue-rows/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the queue rows test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
