#!/bin/zsh
cd "${0:A:h}/.."
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
grep -oE 'static let [a-zA-Z]+ = "https://raw.githubusercontent.com/backroom-app/[^"]+"' Backroom/Core/Modules/ModuleMoves.swift |
while IFS= read -r line; do
  name=${${line#static let }%% *}
  url=${${line#*\"}%\"}
  rest=${url#https://raw.githubusercontent.com/backroom-app/}
  repo=${rest%%/*}
  file=${rest#*/main/}
  commit=$(git ls-remote "https://github.com/backroom-app/$repo" refs/heads/main | cut -f1)
  [[ -n $commit ]] || { print -r -- "$name: main of backroom-app/$repo could not be read"; continue }
  curl -fsSL -o "$work/$name.js" "https://raw.githubusercontent.com/backroom-app/$repo/$commit/$file" || { print -r -- "$name: $file could not be read at $commit"; continue }
  sum=$(sha256sum "$work/$name.js" | cut -c1-64)
  pinned=$(grep -A1 "Pin(url: ModuleMoves.$name," Backroom/Core/Modules/ModulePins.swift | grep -oE '[0-9a-f]{64}')
  if [[ $sum == $pinned ]]; then
    print -r -- "$name: pinned copy is main ($commit)"
  else
    print -r -- "$name: main moved: commit $commit sha256 $sum (pinned ${pinned:-none}). Read the diff, then put both in ModulePins.swift"
  fi
done
