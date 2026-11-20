#!/bin/zsh
cd "${0:A:h}/.."
decls=$(grep -rEn '^[[:space:]]*enum[[:space:]]+PlayerStyle\b' AppleMusicReplica/Views/MCUI)
count=$(print -r -- "$decls" | grep -c .)
[[ $count -le 1 ]] && exit 0
print -r -- "enum PlayerStyle must be declared once under Views/MCUI, found $count:"; print -r -- "$decls"; exit 1
