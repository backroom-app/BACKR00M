#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/one-playlist-diff.sh History/ZZDiffProbe.swift 'let added = after.items.filter { !beforeSet.contains($0) }'
[[ $code -ne 0 ]] || { print "one-playlist-diff guard missed a hand-made added list"; exit 1 }
probe_run scripts/one-playlist-diff.sh History/ZZDiffProbe.swift 'let gone = Set(old).subtracting(Set(new))'
[[ $code -ne 0 ]] || { print "one-playlist-diff guard missed a set subtraction"; exit 1 }
probe_run scripts/one-playlist-diff.sh History/ZZDiffProbe.swift 'let change = PlaylistDiff(from: before.items, to: after.items)'
[[ $code -eq 0 ]] || { print "one-playlist-diff guard flagged the shared diff"; exit 1 }
scripts/one-playlist-diff.sh || exit 1
