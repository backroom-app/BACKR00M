library_harness() {
  local dir=$1 mode=${2:-stand-in} app=$PWD/Backroom lib=$PWD/scripts/tests/lib
  {
    print -r -- 'import Foundation'
    if [[ $mode == stand-in ]]; then
      print -r -- '@MainActor'
      print -r -- 'final class FavoritesStore {'
      print -r -- '    init(_: borrowing LibraryWrite) {}'
      print -r -- '    var favorite: Set<String> = []'
      print -r -- '    var toggled: [String] = []'
      print -r -- '    func isFavorite(songID: String) -> Bool { favorite.contains(Self.stableKey(songID)) }'
      print -r -- '    func toggle(_: borrowing LibraryWrite, _ item: MediaItem) {'
      print -r -- '        toggled.append(item.id)'
      print -r -- '        let key = Self.stableKey(item.id)'
      print -r -- '        if favorite.contains(key) { favorite.remove(key) } else { favorite.insert(key) }'
      print -r -- '    }'
      print -r -- '    func set(_ write: borrowing LibraryWrite, _ item: MediaItem, favorite on: Bool) {'
      print -r -- '        if favorite.contains(Self.stableKey(item.id)) != on { toggle(write, item) }'
      print -r -- '    }'
      print -r -- '    var remembered: [String] = []'
      print -r -- '    func remember(_: borrowing LibraryWrite, _ items: [MediaItem]) { remembered += items.map(\.id) }'
      print -r -- '    var moved: [(streamIDs: [String], copy: String)] = []'
      print -r -- '    func moveDownloaded(_: borrowing LibraryWrite, streamIDs: [String], to copy: MediaItem) { moved.append((streamIDs, copy.id)) }'
      awk '/static func stableKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/FavoritesStore.swift
      print -r -- '}'
    else
      sed -n '/^struct SavedFileFormat/,/^struct SavedFileUnreadable/p' $app/Backend/SavedData/SavedFile.swift
    fi
    print -r -- 'enum DatabaseStore {'
    awk '/static func canonicalOverrideKey\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $app/Backend/Library/DatabaseStore.swift
    print -r -- '}'
    sed -n '/^struct LocalAlbum/,/^}/p' $app/Backend/Library/MediaLibrary.swift
  } > $dir/real.swift
  harness_state=$app/Backend/State/LibraryState.swift
  [[ $mode == stand-in ]] && harness_state=$dir/LibraryState.swift
  harness_sources=("$app/Core/Models/MusicModels.swift" "$app/Core/History/HistoryModels.swift" "$app/Core/History/PlaylistHistoryChange.swift" "$app/Core/History/LibraryEditUndo.swift" "$app/Core/Library/UserPlaylist.swift" "$app/Core/Library/AlbumOrder.swift" "$app/Core/Library/SongKey.swift" "$app/Core/Library/FavoriteMove.swift" "$app/Core/Library/AlbumLookup.swift" "$app/Core/Library/LibraryLists.swift" "$app/Core/Library/VersionedMemo.swift" "$app/Core/Library/FileTags.swift" "$app/Core/Library/LibraryHit.swift" "$app/Core/Library/LibraryArchive.swift" "$app/Core/Albums/VersionDuplicates.swift" "$app/Core/Support/TagText.swift" "$app/Core/Library/ArchiveTitle.swift" $dir/real.swift $PWD/scripts/tests/library-apply/stubs.swift "$app/Backend/State/LibraryFiles.swift" "$app/Backend/State/LibraryChange.swift"
    $harness_state)
  harness_sources+=("$app/Core/Downloads/DownloadJobSnapshot.swift")
  harness_flags=(-warnings-as-errors)
  if [[ $mode == stand-in ]]; then
    {
      awk '/^extension LibraryMirrors \{/ { skip = 1; next } skip && /^}$/ { skip = 0; next } !skip { print }' $app/Backend/State/LibraryState.swift
      print -r -- 'extension LibraryMirror {'
      print -r -- '    static func favorites(_ keys: Set<String>, kept: [MediaItem]) -> LibraryMirror { LibraryMirror(.favorites(keys, kept: kept)) }'
      print -r -- '    static func playlists(_ all: [UserPlaylist]) -> LibraryMirror { LibraryMirror(.playlists(all)) }'
      print -r -- '}'
    } > $harness_state
    harness_sources+=($PWD/scripts/tests/library-apply/store-stand-ins.swift)
  else
    harness_sources+=("$app/Core/Library/PlaylistBook.swift" "$app/Core/Library/FavoritesFile.swift" "$app/Core/Store/StableJSON.swift"
      "$app/Backend/State/LibraryShelf.swift" "$app/Backend/Library/PlaylistStore.swift" "$app/Backend/Library/FavoritesStore.swift"
      $lib/real-stores-stubs.swift)
    mkdir -p $dir/combine
    swiftc -swift-version 6 -parse-as-library -emit-library -static -emit-module -module-name Combine -emit-module-path $dir/combine/Combine.swiftmodule \
      -o $dir/combine/libCombine.a $lib/combine-stand-in.swift >$dir/combine/build.log 2>&1 || { print -r -- "FAIL: the Combine stand-in does not build"; cat $dir/combine/build.log; return 1 }
    harness_flags+=(-I $dir/combine -L $dir/combine -lCombine)
    harness_probes=$app/Debug/LibraryWriteProbes.swift
  fi
}
