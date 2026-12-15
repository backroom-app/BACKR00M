#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0

starters='AlbumDownloads\.(file|download)[[:space:]]*\(|OfflineDownloadManager|\.prepend\(\.download\)|case[[:space:]].*\bdownload\b.*\bmapFound\b'

clean_files() {
  local root=$1
  print -l -- $root/Backroom/Backend/Clean/*.swift(N) $root/Backroom/Core/Clean/*.swift(N) $root/Backroom/Views/NowPlaying/CleanSongSheet.swift(N)
}

check() {
  local root=$1 hits
  hits=$(grep -nE "$starters" $(clean_files $root) 2>/dev/null)
  [[ -z $hits ]] || { print -r -- "$hits"; return 1 }
  grep -q 'CleanJobs.hasAudio(track)' $root/Backroom/Views/NowPlaying/CleanSongSheet.swift || { print -r -- "CleanSongSheet offers Clean Song without asking CleanJobs.hasAudio"; return 1 }
  grep -q 'CleanText.notSaved' $root/Backroom/Views/NowPlaying/CleanSongSheet.swift || { print -r -- "CleanSongSheet does not say why a song not on the phone can't be cleaned"; return 1 }
  return 0
}

out=$(check $probe_root) || { print -r -- "FAIL: cleaning a song starts a download (owner: never download the whole song for a clean version):"; print -r -- "$out"; fail=1 }

planted=$probe_root/Backroom/Backend/Clean/Planted.swift
print -r -- 'enum Planted { static func get(_ t: MediaItem) async -> URL? { await AlbumDownloads.file(for: t) } }' > $planted
check $probe_root >/dev/null && { print -r -- "FAIL: a planted AlbumDownloads.file call in Backend/Clean passed"; fail=1 }
print -r -- 'enum Planted { static let m = OfflineDownloadManager.shared }' > $planted
check $probe_root >/dev/null && { print -r -- "FAIL: a planted OfflineDownloadManager use in Backend/Clean passed"; fail=1 }
rm -f $planted

exit $fail
