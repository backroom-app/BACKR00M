library_harness() {
  local dir=$1 app=$PWD/Backroom
  {
    print -r -- 'import Foundation'
    print -r -- '@MainActor'
    print -r -- 'final class FavoritesStore {'
    print -r -- '    init(_: borrowing LibraryWrite) {}'
    print -r -- '    var favorite: Set<String> = []'
    print -r -- '    var toggled: [String] = []'
    print -r -- '    func isFavorite(songID: String) -> Bool { favorite.contains(songID) }'
    print -r -- '    func toggle(_: borrowing LibraryWrite, _ item: MediaItem) {'
    print -r -- '        toggled.append(item.id)'
    print -r -- '        if favorite.contains(item.id) { favorite.remove(item.id) } else { favorite.insert(item.id) }'
    print -r -- '    }'
    print -r -- '    var remembered: [String] = []'
    print -r -- '    func remember(_: borrowing LibraryWrite, _ items: [MediaItem]) { remembered += items.map(\.id) }'
    awk '/static func stableKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/FavoritesStore.swift
    print -r -- '}'
    print -r -- 'enum DatabaseStore {'
    awk '/static func canonicalOverrideKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/DatabaseStore.swift
    print -r -- '}'
    sed -n '/^struct LocalAlbum/,/^}/p' $app/Backend/Library/MediaLibrary.swift
  } > $dir/real.swift
  harness_sources=("$app/Core/Models/MusicModels.swift" "$app/Core/History/HistoryModels.swift" "$app/Core/History/PlaylistHistoryChange.swift" "$app/Core/Library/UserPlaylist.swift" $dir/real.swift $PWD/scripts/tests/library-apply/stubs.swift
    "$app/Backend/State/LibraryState.swift")
}
