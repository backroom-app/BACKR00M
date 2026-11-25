#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/box-above-action.py ZZBoxAboveProbe.swift 'let probe = List {
    Section {
        Text("box")
    }
    ListActionSection { Text("button") }
}'
[[ $code -ne 0 ]] || { print "box-above-action guard missed a box without the half gap"; exit 1 }
python3 scripts/box-above-action.py || exit 1
