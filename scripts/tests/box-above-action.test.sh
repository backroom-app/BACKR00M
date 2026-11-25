#!/bin/zsh
cd "${0:A:h}/../.."
f=AppleMusicReplica/Views/ZZBoxAboveProbe.swift
print -r -- 'let probe = List {
    Section {
        Text("box")
    }
    ListActionSection(padded: true) { Text("button") } footer: { EmptyView() }
}' > "$f"
python3 scripts/box-above-action.py >/dev/null; code=$?
rm -f "$f"
[[ $code -ne 0 ]] || { print "box-above-action guard missed a box without the half gap"; exit 1 }
python3 scripts/box-above-action.py || exit 1
