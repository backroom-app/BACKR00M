#!/bin/zsh
here=${0:A:h}
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
baseline=${ONE_STATE_BASELINE:-$here/one-state.baseline}
[[ "$baseline" == /* ]] || baseline=$PWD/$baseline
cd "${AMR_GUARD_ROOT:-$here/..}"
root=${1:-AppleMusicReplica}
signals='\.(AMRDatabaseDidChange|AMRLibraryDidRefresh|AMRDownloadBatchCompleted)\b|albumIndexDidChange|Notification\.Name\("[^"]*(Library|Database|Album|Playlist|Favorite|Download|Tag)'
writes='DatabaseStore\.(setTagOverrides?|writeTagOverridesFile|applyOverridesToEntriesAndPersist|mergeAlbums|unmergeAlbums)\(|PlaylistStore\.shared\.(create|rename|delete|add|remove|reorder|replaceArtwork)\(|FavoritesStore\.shared\.(toggle|remember)\(|MediaLibrary\.shared\.albums *=|\.apply\(\.(favorites|playlists|downloads|queue)\('
current=$(find "$root" -name '*.swift' ! -path '*/Backend/State/*' -exec grep -HE "$signals|$writes" {} + \
  | awk '{ i = index($0, ":"); f = substr($0, 1, i - 1); s = substr($0, i + 1); gsub(/^[ \t]+|[ \t]+$/, "", s); print f "\t" s }' \
  | grep -v -E '/Backend/Library/(DatabaseStore|OfflineDownloadManager)\.swift'$'\t''DatabaseStore\.(setTagOverrides?|writeTagOverridesFile)\(' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Library data changes go through LibraryState.apply (Backend/State/, see docs/STATE.md): no new library-change notifications, albumIndexDidChange listeners, or tag/merge/playlist/favorite writes outside apply. Whole favorites, playlists, downloads and queue lists reach apply only through LibraryMirrors (Backend/State/)."
  print -r -- "$new"; exit 1
fi
