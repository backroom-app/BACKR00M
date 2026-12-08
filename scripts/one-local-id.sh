#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
root=${1:-AppleMusicReplica}
hits=$(grep -rn --include='*.swift' -E '"local\.\\\(' "$root" | grep -v '/Backend/Library/DatabaseStore\.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Song ids for files come only from DatabaseStore.localID(url): it spells the folder one way (/private/var), so the scanner, downloads and saved data agree and the library stops reloading itself."
  print -r -- "$hits"; exit 1
fi
