#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(grep -rnE '%[0-9]*l?d:%02l?d' "$root" --include='*.swift' | grep -v "/Views/Shared/SongLength.swift:\|/Views/MCUI/\|/Views/Settings/Chroma/")
if [[ -n "$hits" ]]; then
  print -r -- "Song lengths and play times are written only by SongLength.text / SongLength.clock (Views/Shared/SongLength.swift): no own m:ss formatting."
  print -r -- "$hits"; exit 1
fi
