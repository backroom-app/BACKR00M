#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
fail=0

check() {
  local root=$1 pipeline=$1/Backroom/Backend/Clean/CleanPipeline.swift run=$1/Backroom/Core/Clean/CleanRun.swift
  grep -q 'await AlbumDownloads.file(for: track)' $pipeline || { print -r -- "CleanPipeline does not download a song not on the phone through AlbumDownloads.file"; return 1 }
  grep -q 'send(.prepend(.download))' $pipeline || { print -r -- "CleanPipeline does not show the download as the first step"; return 1 }
  grep -qE 'case download, ' $run || { print -r -- "CleanStep has no download step"; return 1 }
  grep -qE 'DownloadTask|URLSession|downloadTask|dataTask' $pipeline && { print -r -- "CleanPipeline downloads on its own instead of through AlbumDownloads"; return 1 }
  return 0
}

out=$(check $probe_root) || { print -r -- "FAIL: Make Clean on a song not saved on the phone downloads it first, through the existing download path (owner, Dec 15: B):"; print -r -- "$out"; fail=1 }

pipeline=$probe_root/Backroom/Backend/Clean/CleanPipeline.swift
if [[ $fail == 0 ]]; then
  cp $pipeline $probe_root/kept
  print -r -- 'let s = URLSession.shared' >> $pipeline
  check $probe_root >/dev/null && { print -r -- "FAIL: a planted URLSession in CleanPipeline passed"; fail=1 }
  cp $probe_root/kept $pipeline
  sed -i.bak 's/await AlbumDownloads.file(for: track)/nil as URL?/' $pipeline && rm -f $pipeline.bak
  check $probe_root >/dev/null && { print -r -- "FAIL: a pipeline that never downloads passed"; fail=1 }
  cp $probe_root/kept $pipeline
fi
exit $fail
