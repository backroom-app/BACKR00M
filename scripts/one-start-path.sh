#!/bin/zsh
cd "${0:A:h}/.."
setopt extendedglob
root=${1:-Backroom}
baseline=${ONE_START_PATH_BASELINE:-scripts/one-start-path.baseline}
typeset -A allowed
if [[ -f $baseline ]]; then
  while IFS= read -r entry; do [[ -n $entry ]] && allowed[$entry]=$(( ${allowed[$entry]:-0} + 1 )); done < $baseline
fi
found=()
while IFS= read -r hit; do
  [[ -z $hit ]] && continue
  file=${hit%%:*}; rest=${hit#*:}; text=${rest#*:}
  file=${file#$root/}
  key="$file	${${text##[[:space:]]#}%%[[:space:]]#}"
  if (( ${allowed[$key]:-0} > 0 )); then allowed[$key]=$(( allowed[$key] - 1 )); continue; fi
  found+=("$hit")
done < <(grep -rnE '(^|[^A-Za-z_])player\.play\([^)]|queue: \[[a-z_][A-Za-z_.]*(\[[^]]*\])?\]' $root --include='*.swift' \
  | grep -v -e '/Backend/Playback/StartPlayback.swift:' -e '/Backend/Playback/PlaybackCoordinator' -e '/Views/MCUI/')
if (( ${#found} )); then
  print -r -- "Songs start only through StartPlayback (album, song(_:in:), song(_:) for a lone song, found(_:) for a looked-up one), so every start gets the same queue, error toast and lock-screen controls. No player.play(...) and no one-song queue outside it:"
  print -rl -- $found
  exit 1
fi
exit 0
