#!/bin/zsh
cd "${0:A:h}"
root=${1:-../AppleMusicReplica}
bad=""
for f in $(grep -rl 'AlbumActionRow(' "$root" --include='*.swift' | grep -v -e AlbumDetailView.swift -e AlbumActionRow.swift); do
  grep -q 'List {\|List(' "$f" || continue
  grep -q 'ListActionSection' "$f" || bad+="$f"$'\n'
done
if [[ -n "$bad" ]]; then
  print -r -- "An action row inside a list goes in ListActionSection so its spacing matches everywhere:"
  print -rn -- "$bad"; exit 1
fi
