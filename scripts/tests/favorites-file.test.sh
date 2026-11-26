#!/bin/zsh
cd "${0:A:h}/../.."
hits=$(grep -rn '"Favorites\.json"' AppleMusicReplica --include='*.swift' | grep -v 'Backend/Local/FavoritesFile\.swift')
[[ -z "$hits" ]] || { print -r -- "Name Favorites.json only through FavoritesFile.name:"; print -r -- "$hits"; exit 1 }
out=${TMPDIR:-/tmp}/favorites-file-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/FavoritesFile.swift scripts/tests/favorites-file/main.swift 2>&1 || exit 1
"$out"
