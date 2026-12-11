#!/bin/zsh
cd "${0:A:h}/../.."
hits=$(grep -rn '"Favorites\.json"' Backroom --include='*.swift' | grep -v 'Core/Library/FavoritesFile\.swift')
[[ -z "$hits" ]] || { print -r -- "Name Favorites.json only through FavoritesFile.name:"; print -r -- "$hits"; exit 1 }
