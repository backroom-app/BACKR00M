#!/bin/zsh
cd "${0:A:h}/.."
fail=0
here=tests/floating-button-on-lane
out=$(./$here/check.sh $here/good 2>&1) || { print -r -- "FAIL good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./$here/check.sh $here/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL bad fixture passed"; fail=1 }
for name in OwnOverlay.swift OwnInset.swift OwnStack.swift; do
  [[ $out == *$name* ]] || { print -r -- "FAIL bad fixture $name was not caught:"; print -r -- "$out"; fail=1 }
done
real=$(./$here/check.sh 2>&1) || { print -r -- "FAIL floating buttons placed by hand, off the music bar's lane:"; print -r -- "$real"; fail=1 }
[[ $fail == 0 ]] && print "ok   every floating button rides the shared lane above the music bar or tab bar, and planted hand-placed ones are caught"
exit $fail
