#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
state=$app/Backend/State/LibraryState.swift
{
  print -r -- 'import Foundation'
  print -r -- '@MainActor'
  print -r -- 'final class FavoritesStore {'
  print -r -- '    static let shared = FavoritesStore()'
  print -r -- '    var favorite: Set<String> = []'
  print -r -- '    var toggled: [String] = []'
  print -r -- '    func isFavorite(songID: String) -> Bool { favorite.contains(songID) }'
  print -r -- '    func toggle(_ item: MediaItem) {'
  print -r -- '        toggled.append(item.id)'
  print -r -- '        if favorite.contains(item.id) { favorite.remove(item.id) } else { favorite.insert(item.id) }'
  print -r -- '    }'
  print -r -- '    func remember(_ items: [MediaItem]) {}'
  awk '/static func stableKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/FavoritesStore.swift
  print -r -- '}'
  print -r -- 'enum DatabaseStore {'
  awk '/static func canonicalOverrideKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/DatabaseStore.swift
  print -r -- '}'
  sed -n '/^struct LocalAlbum/,/^}/p' $app/Backend/Library/MediaLibrary.swift
} > $tmpdir/real.swift
out=$tmpdir/library-apply-test
if ! swiftc -swift-version 6 -o "$out" "$app/Core/Models/MusicModels.swift" $tmpdir/real.swift scripts/tests/library-apply/stubs.swift \
    $state scripts/tests/library-apply/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library apply test does not build:"; grep -m8 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out"
