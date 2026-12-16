#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
need() {
  grep -qF -- "$2" "$1" || { print -r -- "FAIL $3"; fail=1 }
}
coordinator=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
network=$app/Backend/Playback/NetworkPath.swift
need $coordinator 'PlaybackRules.cacheOrder(active: active, ahead: ahead, behind: behind, playing: isPlaying)' "preloading does not take its order from PlaybackRules.cacheOrder"
need $coordinator 'publisher(for: \.isPlaybackLikelyToKeepUp)' "preloading does not wait for a new stream to buffer"
need $coordinator 'guard !waitingForStreamBuffer else { return }' "new preloads start while the playing stream is still buffering"
grep -A1 -F '.combineLatest(item.publisher(for: \.status))' $coordinator | grep -qF '.receive(on: Work.main)' || { print -r -- "FAIL the buffer watch runs its check before moving to the main thread (the item's updates can come from any thread)"; fail=1 }
need $coordinator 'guard !pausedByUser, let item = bufferingItem, item === currentPlayerItem else { return false }' "a song paused before its stream buffered keeps holding every preload"
need $coordinator 'didSet { if pausedByUser, !oldValue, bufferingItem != nil { pumpCache() } }' "pausing a song that holds preloads does not start them"
need $network 'path.isConstrained' "preloading does not know about Low Data Mode"
need $network 'PlaybackRules.mayPreload(wifiOnly: wifiOnly, metered: expensive.current, lowData: lowData.current)' "the network check does not use PlaybackRules.mayPreload"
out=$tmpdir/preload-order-test
if ! swiftc -swift-version 6 -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Playback/PlaybackRules.swift $app/Backend/Playback/PlaybackRules+RepeatMode.swift scripts/tests/preload-order/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the preload order test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
