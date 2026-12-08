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
grep -A1 'guard start(), watch.rescans(scannedOnce: MediaLibrary.shared.hasScannedOnce) else { return }' $watcher | grep -q 'refresh(forceScan: true)' \
  || { echo "FAIL turning the watcher back on rescans only when it had been off, after a trip to the background or the first scan"; fail=1 }
grep -A1 'if phase == .active {' $view | grep -qF 'MusicFolderWatch.shared.resume()' \
  || { echo "FAIL returning to the app does not go through MusicFolderWatch.resume()"; fail=1 }
grep -qF '.task { MusicFolderWatch.shared.resume() }' $view \
  || { echo "FAIL showing the Library page does not go through MusicFolderWatch.resume(), so a start there can swallow the rescan"; fail=1 }
grep -q 'MusicFolderWatch.shared.start()' $view \
  && { echo "FAIL the Library page starts the watcher without asking whether to rescan"; fail=1 }
grep -q 'refresh(forceScan: true)' $view \
  && { echo "FAIL the Library page starts a forced rescan of its own"; fail=1 }
grep -qF '.task { if !library.hasScannedOnce { await library.refresh() } }' $view \
  || { echo "FAIL showing the Library page again reloads only until the first scan"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: folder watch rescan"
exit $fail
