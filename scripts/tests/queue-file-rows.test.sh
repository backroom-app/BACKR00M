#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/AppleMusicReplica
rows=$app/Views/QueueTab/QueueFileRows.swift
library=$app/Backend/Library/MediaLibrary.swift
fail=0
grep -qF '.task(id: state.refreshes)' $rows \
  || { echo "FAIL the Queue file rows (missing songs, Deleted Songs, Album Artwork) are not read again after every library refresh, so scans that only change artwork or the Archive folder leave them out of date"; fail=1 }
grep -qF 'private let state = LibraryState.shared' $rows \
  || { echo "FAIL the Queue file rows do not read the library's refresh count"; fail=1 }
grep -q 'onChange(of: library.isScanning)' $rows \
  && { echo "FAIL the Queue file rows read everything twice when a scan ends (the refresh after it reads them again)"; fail=1 }
grep -A1 'func refresh(forceScan: Bool = false) async {' $library | grep -qF 'defer { LibraryState.shared.apply(.refreshed) }' \
  || { echo "FAIL a library refresh no longer says it refreshed once every scan it started or waited for has ended"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: queue file rows"
exit $fail
