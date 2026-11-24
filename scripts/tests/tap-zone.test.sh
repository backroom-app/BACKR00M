#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZTapZoneProbe.swift
print -r -- 'let probe = Image(systemName: "x").contentShape(Rectangle().inset(by: -11))' > "$f"
scripts/tap-zone-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "tap-zone guard missed a hand-made tap area"; exit 1 }
scripts/tap-zone-one-path.sh || exit 1
scripts/header-trailing-icon-one-path.sh || exit 1
