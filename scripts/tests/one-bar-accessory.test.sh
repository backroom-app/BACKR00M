#!/bin/zsh
cd "${0:A:h}/.."
fail=0
here=tests/one-bar-accessory
out=$(./$here/check.sh $here/good 2>&1) || { print -r -- "FAIL good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./$here/check.sh $here/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL bad fixture passed"; fail=1 }
for name in Position.swift Insets.swift Center.swift Width.swift BarAccessory.swift Second.swift; do
  [[ $out == *$name* ]] || { print -r -- "FAIL bad fixture $name was not caught:"; print -r -- "$out"; fail=1 }
done
real=$(./$here/check.sh 2>&1) || { print -r -- "FAIL the app has floating accessories that place themselves off the music bar's lane:"; print -r -- "$real"; fail=1 }
[[ $fail == 0 ]] && print "ok   every floating accessory above the music bar goes through .barAccessory, and planted hand placements are caught"
exit $fail
