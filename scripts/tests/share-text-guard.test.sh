#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZShareGuardProbe.swift
print -r -- 'func probe() { ShareKit.present(["\(song.title) — \(song.artistName)"]) }' > "$f"
scripts/share-text-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "share-text guard missed a hand-built share"; exit 1 }
scripts/share-text-one-path.sh || exit 1
