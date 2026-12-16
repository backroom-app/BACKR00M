#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
store=$probe_root/Backroom/Backend/History/TrailStore.swift
fail=0
shared=$(awk '/static let shared/ { on = 1 } on { print } on && /\)$/ { exit }' $store)
if print -r -- "$shared" | grep -q 'DatabaseStore.folder'; then
  print -r -- "FAIL the Listening Map trail (where and how fast you went) is saved in Documents, which the Files app, a USB Mac and backups can read; Info.plist says it stays on the iPhone: keep it in Application Support (TrailStore.place)"
  fail=1
fi
print -r -- "$shared" | grep -q 'TrailStore.place' || { print -r -- "FAIL TrailStore.shared does not use TrailStore.place"; fail=1 }
place=$(awk '/static let place/ { on = 1 } on { print } on && /^    }\(\)$/ { exit }' $store)
print -r -- "$place" | grep -q 'applicationSupportDirectory' || { print -r -- "FAIL the trail's place is not in Application Support"; fail=1 }
print -r -- "$place" | grep -q 'isExcludedFromBackup = true' || { print -r -- "FAIL the trail goes into device and iCloud backups"; fail=1 }
print -r -- "$place" | grep -q 'FileProtectionType.completeUnlessOpen' || { print -r -- "FAIL the trail's folder has no Data Protection class of its own"; fail=1 }
print -r -- "$place" | grep -q 'moveItem' || { print -r -- "FAIL a trail saved in Documents by an older build is not moved"; fail=1 }
exit $fail
