#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
body() {
  [[ -f $2 ]] || return 0
  awk -v name="$1" '
    $0 ~ "func " name "\\(" { copying = 1 }
    copying { print }
    copying && /^    }$/ { exit }
  ' $2
}
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
db=$app/Backend/Library/DatabaseStore.swift
art=$app/Backend/Artwork/ArtworkStore.swift
load=$(body loadEntries $db)
need "$load" 'TagOverrideMatch.keysByFilename(overrides.keys)' "loading the library walks every tag-override key again for each song with no exact key"
need "$load" 'byFilename: byFilename' "loading the library builds the filename index but does not use it"
reapply=$(body applyOverridesToEntriesAndPersist $db)
need "$reapply" 'TagOverrideMatch.keysByFilename(map.keys)' "re-applying tag edits walks every tag-override key again for each song with no exact key"
need "$reapply" 'byFilename: byFilename' "re-applying tag edits builds the filename index but does not use it"
raw=$(body applyingOverrideRaw $db)
need "$raw" 'TagOverrideMatch.lone(named: name, in: map, byFilename:' "a song with no exact tag-override key is not matched through TagOverrideMatch"
never "$raw" 'for (k, v) in map' "a song with no exact tag-override key still walks every key"
add=$(body addToLibrary $db)
never "$add" 'decodedByPath = nil' "Add to Library throws the decoded library away, so the next reader decodes every song again"
never "$add" '_ = loadEntries()' "Add to Library decodes the whole library before adding a row"
need "$add" 'reapplying(entry, overrides: overrides)' "Add to Library puts new rows in the decoded library without their tag edits"
scan=$(awk '/static func scanIncremental\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/LibraryScanner.swift)
need "$scan" 'TagOverrideMatch.keysByFilename(overrides.keys)' "the scan re-reads the tag overrides and walks every key for each parsed song"
need "$(body applyingCustomArtwork $db)" 'URL(fileURLWithPath: artPath, isDirectory: false)' "a song's custom cover path is checked on disk once more than needed"
need "$(body rebasedArtworkURL $art)" 'if isDirectlyInArtworkFolder(url.path) { return url }' "every cover already in the live Artwork folder is checked on disk on each library load"
{
  print -r -- 'import Foundation'
  print -r -- 'enum DatabaseStore {'
  body canonicalLocalPath $db
  print -r -- '}'
  print -r -- 'enum ArtworkStore {'
  print -r -- '    nonisolated(unsafe) static var artworkFolder = URL(fileURLWithPath: "/")'
  grep -F 'static let liveArtworkFolderPath' $art
  body isDirectlyInArtworkFolder $art
  body rebasedArtworkURL $art
  print -r -- '}'
} > $tmpdir/artwork.swift
out=$tmpdir/library-decode-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Library/TagOverrideMatch.swift" $tmpdir/artwork.swift scripts/tests/library-decode/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library decode test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" "$tmpdir/container" || fail=1
exit $fail
