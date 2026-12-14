#!/bin/zsh
here=${0:A:h}
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
baseline=${ONE_STATE_BASELINE:-$here/one-state.baseline}
[[ "$baseline" == /* ]] || baseline=$PWD/$baseline
cd "${AMR_GUARD_ROOT:-$here/..}"
root=${1:-Backroom}
signals='\.(AMRDatabaseDidChange|AMRLibraryDidRefresh|AMRDownloadBatchCompleted)\b|albumIndexDidChange|Notification\.Name\("[^"]*(Library|Database|Album|Playlist|Favorite|Download|Tag)'
writes='DatabaseStore\.(setTagOverrides?|writeTagOverridesFile|applyOverridesToEntriesAndPersist|mergeAlbums|unmergeAlbums)\(|DatabaseStore\.(deleteFromDatabase|regenerateDatabase|mutate)\b|MediaLibrary\.shared\.albums *=|\.apply\(\.(favorites|playlists|queue)\('
current=$(find "$root" -name '*.swift' ! -path '*/Backend/State/*' ! -path '*/Backend/Library/LibraryDisk.swift' -exec grep -HE "$signals|$writes" {} + \
  | awk '{ i = index($0, ":"); f = substr($0, 1, i - 1); s = substr($0, i + 1); gsub(/^[ \t]+|[ \t]+$/, "", s); print f "\t" s }' \
  | sort)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
door=$root/Backend/Downloads/Downloads.swift
fed=$(find "$root" -name '*.swift' ! -path "$door" -exec grep -HnE '\.(downloads|downloadLine)\(' {} + \
  | grep -vE "^$root/Backend/State/LibraryState\.swift:[0-9]+:[[:space:]]*case \.")
if [[ -n "$fed" ]]; then
  print -r -- "Download jobs and the batch line reach LibraryState only from the downloads door (Backend/Downloads/Downloads.swift: AlbumDownloads.mirror)."
  print -r -- "$fed"; exit 1
fi
new=$(comm -13 <(sort "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Library data changes go through LibraryState.apply (Backend/State/, see docs/STATE.md): no new library-change notifications, albumIndexDidChange listeners, or DatabaseStore tag, merge and entry writes outside apply (playlist and favorite writes need a LibraryWrite, which only LibraryState.swift can make). Whole favorites, playlists and queue lists reach apply only through LibraryMirrors (Backend/State/)."
  print -r -- "$new"; exit 1
fi
