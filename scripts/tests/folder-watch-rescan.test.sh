#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
view=$app/Views/Library/LibraryView.swift
watcher=$app/Backend/Library/MusicFolderWatch.swift
door=$app/Backend/State/LibraryStateFiles.swift
fail=0
grep -q 'guard watch.turnOn() else { return false }' $watcher \
  || { echo "FAIL MusicFolderWatch.start() says whether the watcher was off"; fail=1 }
grep -A1 'guard start(), watch.rescans(scannedOnce: MediaLibrary.shared.hasScannedOnce) else { return }' $watcher | grep -q 'refresh(forceScan: true)' \
  || { echo "FAIL turning the watcher back on rescans only when it had been off, after a trip to the background or the first scan"; fail=1 }
grep -A2 'func watchMusicFolder(_ on: Bool) {' $door | grep -A1 'if on {' | grep -qF 'MusicFolderWatch.shared.resume()' \
  || { echo "FAIL the Library door's watchMusicFolder(true) does not go through MusicFolderWatch.resume()"; fail=1 }
grep -A1 'if phase == .active {' $view | grep -qF 'LibraryState.shared.watchMusicFolder(true)' \
  || { echo "FAIL returning to the app does not go through MusicFolderWatch.resume()"; fail=1 }
grep -qF '.task { LibraryState.shared.watchMusicFolder(true) }' $view \
  || { echo "FAIL showing the Library page does not go through MusicFolderWatch.resume(), so a start there can swallow the rescan"; fail=1 }
grep -qE 'MusicFolderWatch\.shared\.start\(\)' $view $door \
  && { echo "FAIL the Library page starts the watcher without asking whether to rescan"; fail=1 }
grep -q 'refresh(forceScan: true)' $view \
  && { echo "FAIL the Library page starts a forced rescan of its own"; fail=1 }
grep -qE 'hasScannedOnce|\.refresh\(' $view \
  && { echo "FAIL the Library page starts a scan of its own: the loader starts the first scan"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: folder watch rescan"
exit $fail
