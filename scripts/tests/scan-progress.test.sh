#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
scan=$(awk '/private func scanOnce\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/MediaLibrary.swift)
[[ -n $scan ]] || { print -r -- "FAIL MediaLibrary.scanOnce not found"; exit 1 }
progress=$(print -r -- "$scan" | awk '/(scanIncremental|\)) \{ batch in/ { on = 1 } on { print } on && /Work\.background/ { exit }')
need "$progress" 'growing.pending.append(contentsOf: batch)' "scan progress does not just set each batch aside on the main thread"
never "$progress" 'DatabaseStore.applyingOverride(' "scan progress applies tag edits to each batch on the main thread"
never "$progress" 'mergingProgress(' "scan progress re-filters every song already shown on the main thread for each batch of 8"
need "$scan" 'list.merge(pending.map { DatabaseStore.applyingOverride(to: $0, overrides: overrides, byFilename: byFilename) })' "scan progress does not merge the waiting batches, with their tag edits, off the main thread"
need "$scan" 'var list = taken.list ?? ScanProgressList(taken.cached)' "scan progress does not build the keyed song list off the main thread"
scanner=$(cat $app/Backend/Library/LibraryScanner.swift)
need "$scanner" 'static func identityKey(_ item: MediaItem) -> String { ScanProgressList.identityKey(item) }' "the album grouping and the scan list key a file in two places"
out=$tmpdir/scan-progress-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Models/MusicModels.swift" "$app/Backend/Library/ScanProgressList.swift" scripts/tests/scan-progress/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the scan progress test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
