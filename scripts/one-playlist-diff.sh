#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE '\.filter *\(? *\{ *!\(?[A-Za-z_][A-Za-z0-9_.]*\)?\.contains\(|\.subtracting\(' Backroom/Backend/History Backroom/Core/History Backroom/Views/History --include='*.swift' 2>/dev/null | grep -v '^Backroom/Backend/History/PlaylistDiff\.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Which songs a change adds, removes or moves comes from PlaylistDiff (Backend/History/PlaylistDiff.swift): no hand-made Set + filter !contains lists in History code."
  print -r -- "$hits"; exit 1
fi
