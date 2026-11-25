#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/native-segmented.sh ZZSegmentedProbe.swift 'let probe = Picker("x", selection: .constant(0)) { Text("a") }
    .pickerStyle(.segmented)
    .glassCardSurface(cornerRadius: 20)'
[[ $code -ne 0 ]] || { print "native-segmented guard missed a glass-wrapped switcher"; exit 1 }
scripts/native-segmented.sh || exit 1
