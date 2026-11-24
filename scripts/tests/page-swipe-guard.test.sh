#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZSwipeGuardProbe.swift
print -r -- 'func probe() { let target = caught ? 1 : (armed ? 2 : 1) }' > "$f"
scripts/page-swipe-one-path.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "page-swipe guard missed a hand-made landing rule"; exit 1 }
scripts/page-swipe-one-path.sh || exit 1
