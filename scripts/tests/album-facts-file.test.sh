#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
store=$app/Backend/Search/AlbumFactsStore.swift
grep -v '^import os$' $app/Backend/SavedData/SavedFile.swift > $tmpdir/SavedFile.swift
{ print -r -- 'import Foundation'; sed -n '/^final class FileDefaults/,/^}$/p' $app/Backend/Settings/FileDefaults.swift } > $tmpdir/FileDefaults.swift
{
  print -r -- 'import Foundation'
  print -r -- 'enum AppleSearchSuggestions {'
  sed -n '/^    struct AlbumFacts: Sendable, Codable {/,/^    }$/p' $app/Backend/Search/AppleSearchSuggestions.swift
  print -r -- '}'
  print -r -- '@MainActor'
  print -r -- 'enum AlbumFactsStore {'
  awk '/^    typealias Saved = /{on=1} /^    private static func key\(title/{on=0} on' $store
  print -r -- '}'
} > $tmpdir/AlbumFacts.swift
out=$tmpdir/album-facts-file-test
if swiftc -swift-version 6 -o "$out" scripts/tests/album-facts-file/stubs.swift $tmpdir/SavedFile.swift \
    $app/Core/Store/StableJSON.swift $app/Backend/Work/Work.swift $app/Core/Work/Newest.swift $tmpdir/FileDefaults.swift \
    $tmpdir/AlbumFacts.swift scripts/tests/album-facts-file/main.swift >$tmpdir/build.log 2>&1; then
  mkdir -p $tmpdir/run
  SWIFT_BACKTRACE=enable=no "$out" $tmpdir/run 2>&1 || { echo "FAIL album facts move out of settings.json into their own file safely"; fail=1 }
else
  echo "FAIL the album facts file test does not build:"; grep -m3 'error:' $tmpdir/build.log; fail=1
fi
grep -q 'SavedFile<Saved>("Album Facts.json", format: .json)' $store \
  || { echo "FAIL album facts are saved in Album Facts.json"; fail=1 }
grep -q 'file.update(default: \[:\]) { $0\[wanted\] = facts }' $store \
  || { echo "FAIL saving one album's facts changes only that entry of the facts file"; fail=1 }
grep -qE 'JSONEncoder|FileDefaults\.shared\.(set|data)' $store \
  && { echo "FAIL album facts no longer go through settings.json"; fail=1 }
grep -q 'AlbumFactsStore.all()' $app/Backend/Artwork/ArtworkStore.swift \
  || { echo "FAIL artwork cleanup keeps the covers the facts file points at"; fail=1 }
grep -q 'AMRAlbumFacts' $app/Backend/Artwork/ArtworkStore.swift \
  && { echo "FAIL artwork cleanup no longer reads the old settings key"; fail=1 }
grep -q 'Work.later(.utility) { _ = AlbumFactsStore.all() }' $app/App/BackroomApp.swift \
  || { echo "FAIL the facts file is read off the main thread at launch"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: album facts file"
exit $fail
