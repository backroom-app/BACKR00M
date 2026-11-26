#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/tap-zone-one-path.sh ZZTapZoneProbe.swift 'let probe = Image(systemName: "x").contentShape(Rectangle().inset(by: -11))'
[[ $code -ne 0 ]] || { print "tap-zone guard missed a hand-made tap area"; exit 1 }
scripts/tap-zone-one-path.sh || exit 1
scripts/header-trailing-icon-one-path.sh || exit 1
