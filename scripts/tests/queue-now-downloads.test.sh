#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
body=$(awk '/func download\(_ item: MediaItem, to destination/,/^    }$/' $app/Backend/Library/OfflineDownloadManager.swift)
print -r -- "$body" | grep -qF 'Activity.begin(.download' || { print -r -- "FAIL a song download never shows under Now in the Queue tab (OfflineDownloadManager.download begins no Activity)"; fail=1 }
print -r -- "$body" | grep -qF 'Activity.end(' || { print -r -- "FAIL a finished song download never lands in Recent in the Queue tab (OfflineDownloadManager.download ends no Activity)"; fail=1 }
[[ $fail -eq 0 ]] && print "queue now downloads: ok"
exit $fail
