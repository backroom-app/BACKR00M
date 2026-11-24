#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZSegmentedProbe.swift
print -r -- 'let probe = Picker("x", selection: .constant(0)) { Text("a") }
    .pickerStyle(.segmented)
    .glassCardSurface(cornerRadius: 20)' > "$f"
scripts/native-segmented.sh >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "native-segmented guard missed a glass-wrapped switcher"; exit 1 }
scripts/native-segmented.sh || exit 1
