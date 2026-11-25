#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/share-text-one-path.sh ZZShareGuardProbe.swift 'func probe() { ShareKit.present(["\(song.title) — \(song.artistName)"]) }'
[[ $code -ne 0 ]] || { print "share-text guard missed a hand-built share"; exit 1 }
scripts/share-text-one-path.sh || exit 1
