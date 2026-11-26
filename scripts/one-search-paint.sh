#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
file=${1:-AppleMusicReplica/Backend/Search/SearchService.swift}
n=$(grep -c 'Self\.buildRows(' "$file")
(( n <= 1 )) || { print -r -- "$file: search results are painted only by SearchService.paint (one Self.buildRows call; found $n)."; exit 1 }
