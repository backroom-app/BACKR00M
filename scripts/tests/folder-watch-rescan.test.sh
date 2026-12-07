#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
view=$app/Views/Library/LibraryView.swift
watcher=$app/Backend/Library/MusicFolderWatch.swift
fail=0
out=$tmpdir/folder-watch-rescan-test
if swiftc -swift-version 6 -o "$out" $app/Backend/Library/MusicFolderChange.swift scripts/tests/folder-watch-rescan/main.swift >$tmpdir/build.log 2>&1; then
  "$out" || fail=1
else
  echo "FAIL the folder watch test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'guard watch.turnOn() else { return false }' $watcher \
  || { echo "FAIL MusicFolderWatch.start() says whether the watcher was off"; fail=1 }
grep -A1 'if phase == .active, MusicFolderWatch.shared.start() {' $view | grep -q 'refresh(forceScan: true)' \
  || { echo "FAIL returning to the app rescans only when the watcher had been off"; fail=1 }
[[ $(grep -c 'refresh(forceScan: true)' $view) -eq 1 ]] \
  || { echo "FAIL the Library page starts no other forced rescan"; fail=1 }
grep -qF '.task { if !library.hasScannedOnce { await library.refresh() } }' $view \
  || { echo "FAIL showing the Library page again reloads only until the first scan"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: folder watch rescan"
exit $fail
