#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZFavoriteGuardProbe.swift
print -r -- 'let probe = UIImage(systemName: favorited ? "star.fill" : "star")' > "$f"
scripts/favorite-symbol-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "favorite-symbol guard missed a raw star"; exit 1 }
scripts/favorite-symbol-one-path.sh || exit 1
