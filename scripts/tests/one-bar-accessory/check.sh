#!/bin/zsh
root=${1:-${0:A:h}/../../../Backroom}
real=
[[ -z $1 ]] && real=1
fail=0
reads='MiniBarFrame\.shared\.lane|\bbar\.lane\b|BottomStack\.insets\(|PageDotsPlacement\.center\('
places='\.frame\([^)]*width|\.offset\(|\.position\(|\.padding\(\.(leading|trailing|horizontal|bottom)|\.safeAreaPadding\(|alignmentGuide\('
for f in ${(f)"$(grep -rlE "$reads" $root --include='*.swift' | grep -vE '/(MCUI|MCUIHost|Chroma)/')"}; do
  [[ -z $f || $f == */Views/Shared/BarAccessory.swift || $f == */Views/Onboarding/Tips.swift ]] && continue
  print -r -- "FAIL $f reads the music bar's lane outside .barAccessory, so it can size, inset or move itself apart from the bar: put it on .barAccessory { ... } (Views/Shared/BarAccessory.swift), which gives it the bar's width and moves it with the bar every frame"
  grep -nE "$reads|$places" $f
  fail=1
done
defs=$(grep -rlE 'func barAccessory[<(]' $root --include='*.swift')
if [[ $(print -r -- "$defs" | sed '/^$/d' | wc -l) -ne 1 || $defs != */Views/Shared/BarAccessory.swift ]]; then
  print -r -- "FAIL .barAccessory is defined once, in Views/Shared/BarAccessory.swift (found: ${defs:-none})"
  fail=1
fi
accessory=$root/Views/Shared/BarAccessory.swift
if [[ -f $accessory ]] && awk '/^private struct BarAccessory[<:]/ { inside = 1 } inside && /^}/ { inside = 0 } inside && /^[[:space:]]*(if|switch)[[:space:](].*(lane|insets|placed|bar\.)/ { found = 1 } END { exit !found }' $accessory; then
  print -r -- "FAIL $accessory: BarAccessory swaps its views when the music bar is measured or lost, which rebuilds the accessory mid-move: keep one view and change only its padding"
  fail=1
fi
if [[ -n $real ]]; then
  for f in Views/Stats/StatsPageDots.swift Views/Shared/UniversalButton.swift; do
    grep -q '\.barAccessory' $root/$f || { print -r -- "FAIL $f no longer floats its accessory on .barAccessory"; fail=1 }
  done
fi
exit $fail
