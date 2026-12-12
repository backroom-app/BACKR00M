#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
need() {
  print -r -- "$1" | grep -qF -- "$2" || { print -r -- "FAIL $3"; fail=1 }
}
never() {
  print -r -- "$1" | grep -qF -- "$2" && { print -r -- "FAIL $3"; fail=1 }
}
state=$app/Backend/State/LibraryState.swift
commit=$(awk '/    private func commit\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $state)
[[ -n $commit ]] || { print -r -- "FAIL LibraryState.commit not found"; exit 1 }
never "$commit" 'if albums != next' "every library change compares the whole album list twice more after finding what changed"
need "$commit" 'if nextSongs.count != songs.count || nextSongs.keys.contains(where: { songs[$0] == nil }) {' "every library change rebuilds the favorites key map, even when no song came or went"
need "$commit" 'if orderChanged || !removed.isEmpty' "every library change renumbers every song's place, even when no album moved or changed its songs"
{
  print -r -- 'import Foundation'
  print -r -- '@MainActor'
  print -r -- 'final class FavoritesStore {'
  print -r -- '    static let shared = FavoritesStore()'
  print -r -- '    func isFavorite(songID: String) -> Bool { false }'
  print -r -- '    func toggle(_: LibraryWrite, _ item: MediaItem) {}'
  print -r -- '    func remember(_: LibraryWrite, _ items: [MediaItem]) {}'
  awk '/static func stableKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/FavoritesStore.swift
  print -r -- '}'
  print -r -- 'enum DatabaseStore {'
  awk '/static func canonicalOverrideKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/DatabaseStore.swift
  print -r -- '}'
  sed -n '/^struct LocalAlbum/,/^}/p' $app/Backend/Library/MediaLibrary.swift
} > $tmpdir/real.swift
awk -v ref=scripts/tests/library-commit/before-commit.txt '
  /^final class LibraryState \{/ { on = 1; print "@MainActor"; print "@Observable"; print "final class LibraryStateBefore {"; next }
  !on { next }
  /static let shared = LibraryState\(/ { next }
  /^    private func commit\(/ { skip = 1; while ((getline line < ref) > 0) print line; next }
  skip && /^    }$/ { skip = 0; next }
  skip { next }
  { print }
' $state > $tmpdir/before.swift
{ print -r -- 'import Foundation'; print -r -- 'import Observation'; cat $tmpdir/before.swift; } > $tmpdir/before-state.swift
out=$tmpdir/library-commit-test
if ! swiftc -swift-version 6 -o "$out" "$app/Core/Models/MusicModels.swift" $tmpdir/real.swift scripts/tests/library-commit/stubs.swift \
    $state $tmpdir/before-state.swift scripts/tests/library-commit/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library commit test does not build:"; grep -m8 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
