#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
hits=$(grep -rn '"Favorites\.json"' AppleMusicReplica --include='*.swift' | grep -v 'Backend/Library/FavoritesFile\.swift')
[[ -z "$hits" ]] || { print -r -- "Name Favorites.json only through FavoritesFile.name:"; print -r -- "$hits"; exit 1 }
out=$tmpdir/favorites-file-test
swiftc -o "$out" AppleMusicReplica/Backend/Library/FavoritesFile.swift scripts/tests/favorites-file/main.swift 2>&1 || exit 1
"$out"
