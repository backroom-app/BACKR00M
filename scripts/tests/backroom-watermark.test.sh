#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
mark=$(awk '/^struct BackroomWatermark: View/,/^}/' $app/Views/Shared/BackroomWatermark.swift 2>/dev/null)
[[ $mark == *'Text("BACKROOM")'* ]] || { print -r -- "FAIL the app shows a small BACKROOM watermark at the top, for screenshots (owner, Dec 14)"; fail=1 }
[[ $mark == *'.allowsHitTesting(false)'* && $mark == *'.accessibilityHidden(true)'* ]] || { print -r -- "FAIL the watermark never takes a tap and is not read out"; fail=1 }
[[ $mark == *'.foregroundStyle(Palette.secondaryText)'* && $mark == *'.opacity(BackroomWatermark.shade)'* ]] || { print -r -- "FAIL the watermark is subtle: the shared secondary text color at low opacity"; fail=1 }
grep -q '\.overlay(alignment: \.top) { BackroomWatermark() }' $app/App/ContentView.swift || { print -r -- "FAIL the watermark sits over every screen at the top of the safe area, just under the Dynamic Island (ContentView's overlay)"; fail=1 }
exit $fail
