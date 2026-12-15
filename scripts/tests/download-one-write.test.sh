#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
manager=$app/Backend/Library/OfflineDownloadManager.swift
one=$(awk '/func transfer\(_ item: MediaItem, to destination/ { on = 1 } on { print } on && /^    }$/ { exit }' $manager)
[[ -n $one ]] || { print -r -- "FAIL OfflineDownloadManager.transfer(_:to:...) not found"; exit 1 }
never "$one" 'DatabaseStore.setTagOverrides(' "one downloaded song re-applies every saved tag edit to every library row on the main thread"
never "$one" 'DatabaseStore.deleteFromDatabase(' "one downloaded song rewrites the library database once to drop its stream row and again to add its file row"
never "$one" 'repairDatabaseRow(' "one downloaded song plants its file row in a database write of its own"
need "$one" 'LibraryState.shared.apply(.downloadTagged(file: savedURL, tags: override))' "a downloaded song's tags are not saved for its file"
need "$one" 'Self.flushBatchWrites(repairs: [repair], retiredIDs: item.source.isStream ? [item.id] : [], reapplyingTagEdits: true)' "one downloaded song does not drop its stream row and add its file row in one database write, with its tag edits put on a row a rescan already made for its file"
flush=$(awk '/static func flushBatchWrites\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $manager)
need "$flush" 'LibraryState.shared.writeDownloadRows(repairs, retiring: retiredIDs, reapplyingTagEdits: reapplyingTagEdits)' "a download's rows are not written through the LibraryState door"
rows=$(awk '/downloadRows: \{ repairs, retiredIDs, reapplyingTagEdits in/ { on = 1 } on { print } on && /^        },$/ { exit }' $app/Backend/Library/LibraryDisk.swift)
need "$rows" 'overrides: reapplyingTagEdits ? DatabaseStore.loadTagOverrides() : nil' "a download's tag edits are not put on a row a rescan already made for its file"
need "$one" 'if writes == nil { Self.userAskedFor(ids: [item.id]) }' "downloading one song no longer lets a song removed earlier download again"
need "$one" 'if writes == nil, destination == .library, item.source.isStream {' "one streamed song no longer gets a Library row while it downloads"
need "$one" 'if writes == nil, destination == .library {' "a song starred into Favorites gets a Library row"
need "$one" 'await MediaLibrary.shared.refresh(forceScan: true)' "one downloaded song no longer rescans the music folder afterwards"
exit $fail
