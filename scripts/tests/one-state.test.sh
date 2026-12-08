#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
for snippet in 'func probe() { NotificationCenter.default.post(name: .AMRDatabaseDidChange, object: nil) }' \
  'func probe() { NotificationCenter.default.addObserver(forName: .AMRLibraryDidRefresh, object: nil, queue: .main) { _ in } }' \
  'let probeName = Notification.Name("AMRPlaylistsDidChange")' \
  'func probe() { _ = MediaLibrary.shared.albumIndexDidChange.sink { } }' \
  'func probe(_ item: MediaItem) { DatabaseStore.setTagOverride(nil, for: item) }' \
  'func probe(_ albums: [LocalAlbum]) { DatabaseStore.mergeAlbums(albums, intoTitle: "x", albumArtist: nil) }' \
  'func probe(_ id: UUID) { PlaylistStore.shared.delete(id: id) }' \
  'func probe(_ item: MediaItem) { FavoritesStore.shared.toggle(item) }' \
  'func probe() { LibraryState.shared.apply(.playlists([])) }'; do
  probe_run scripts/one-state.sh ZZStateProbe.swift "$snippet"
  [[ $code -ne 0 ]] || { print -r -- "one-state guard missed: $snippet"; exit 1 }
done
probe_run scripts/one-state.sh ZZStateFine.swift 'func probe() { LibraryState.shared.apply(.favorite("x", true)) }'
[[ $code -eq 0 ]] || { print "one-state guard flagged LibraryState.apply"; exit 1 }
scripts/one-state.sh || exit 1
