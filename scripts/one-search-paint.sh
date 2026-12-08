#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
target=${1:-AppleMusicReplica}
n=$(grep -rhoE '(func )?buildRows\(' "$target" --include='*.swift' | grep -vc '^func ')
(( n == 1 )) || { print -r -- "$target: search results are painted only by SearchService.paint (one buildRows call; found $n)."; exit 1 }
