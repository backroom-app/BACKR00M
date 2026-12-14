#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
for snippet in 'func probe() { NotificationCenter.default.post(name: .AMRDatabaseDidChange, object: nil) }' \
  'func probe() { NotificationCenter.default.addObserver(forName: .AMRLibraryDidRefresh, object: nil, queue: .main) { _ in } }' \
  'let probeName = Notification.Name("AMRPlaylistsDidChange")' \
  'func probe() { _ = MediaLibrary.shared.albumIndexDidChange.sink { } }' \
  'func probe(_ item: MediaItem) { DatabaseStore.setTagOverride(nil, for: item) }' \
  'func probe(_ albums: [LocalAlbum]) { DatabaseStore.mergeAlbums(albums, intoTitle: "x", albumArtist: nil) }' \
  'func probe() { LibraryState.shared.apply(.playlists([])) }'; do
  probe_run scripts/one-state.sh ZZStateProbe.swift "$snippet"
  [[ $code -ne 0 ]] || { print -r -- "one-state guard missed: $snippet"; exit 1 }
done
for snippet in 'func probe() { DatabaseStore.deleteFromDatabase(itemIDs: []) }' \
  'func probe() { DatabaseStore.regenerateDatabase() }' \
  'func probe() { _ = DatabaseStore.mutate { _ in } }'; do
  probe_run scripts/one-state.sh ZZStateProbe.swift "$snippet"
  [[ $code -ne 0 ]] || { print -r -- "one-state guard missed a disk-entry write: $snippet"; exit 1 }
done
for file in Backend/Library/OfflineDownloadManager.swift Backend/Library/DatabaseStore.swift; do
  kept=$probe_root/kept-store
  cp $probe_root/Backroom/$file $kept
  print -r -- 'func zzProbe() { DatabaseStore.setTagOverrides([:]) }' >> $probe_root/Backroom/$file
  AMR_GUARD_ROOT=$probe_root scripts/one-state.sh >/dev/null; code=$?
  mv $kept $probe_root/Backroom/$file
  [[ $code -ne 0 ]] || { print -r -- "one-state guard missed a new tag write in $file (only the one pinned in the baseline may stay)"; exit 1 }
done
for plant in 'Backend/Library/OfflineDownloadManager.swift	func zzProbe(_ savedURL: URL, _ override: DatabaseStore.TagOverride) {
DatabaseStore.writeTagOverridesFile([DatabaseStore.canonicalOverrideKey(savedURL.path): override])
}' \
  'Backend/Library/OfflineDownloadManager.swift	func zzProbe() {
DatabaseStore.mutate { entries in
entries.removeAll() } }' \
  'Views/QueueTab/QueueFileRows.swift	func zzProbe() {
DatabaseStore.regenerateDatabase()
}' \
  'Views/QueueTab/QueueFileRows.swift	func zzProbe(_ ids: Set<String>) {
DatabaseStore.deleteFromDatabase(itemIDs: ids)
}'; do
  file=${plant%%$'\t'*}; line=${plant#*$'\t'}
  kept=$probe_root/kept-store
  cp $probe_root/Backroom/$file $kept
  print -r -- "$line" >> $probe_root/Backroom/$file
  AMR_GUARD_ROOT=$probe_root scripts/one-state.sh >/dev/null; code=$?
  mv $kept $probe_root/Backroom/$file
  [[ $code -ne 0 ]] || { print -r -- "one-state guard let an exact copy of a pinned write through in $file: $line"; exit 1 }
done
for snippet in 'func probe() { LibraryState.shared.apply(.downloads([:])) }' \
  'func probe() { LibraryState.shared.apply(.downloadLine(nil)) }' \
  'func probe(_ m: OfflineDownloadManager) { LibraryMirrors.hold([m.$jobs.sink { _ in LibraryState.shared.apply(.downloads([:])) }]) }'; do
  probe_run scripts/one-state.sh ZZStateProbe.swift "$snippet"
  [[ $code -ne 0 ]] || { print -r -- "one-state guard let download jobs reach LibraryState outside the downloads door: $snippet"; exit 1 }
done
kept=$probe_root/kept-store
cp $probe_root/Backroom/Backend/State/LibraryMirrors.swift $kept
print -r -- 'func zzProbe() { LibraryState.shared.apply(.downloadLine("x")) }' >> $probe_root/Backroom/Backend/State/LibraryMirrors.swift
AMR_GUARD_ROOT=$probe_root scripts/one-state.sh >/dev/null; code=$?
mv $kept $probe_root/Backroom/Backend/State/LibraryMirrors.swift
[[ $code -ne 0 ]] || { print -r -- "one-state guard let LibraryMirrors feed download jobs (only the downloads door may)"; exit 1 }
probe_run scripts/one-state.sh ZZStateFine.swift 'func probe() { LibraryState.shared.apply(.favorite("x", true)) }'
[[ $code -eq 0 ]] || { print "one-state guard flagged LibraryState.apply"; exit 1 }
scripts/one-state.sh || exit 1
