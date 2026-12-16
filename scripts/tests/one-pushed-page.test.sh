#!/bin/zsh
cd "${0:A:h}/.."
fail=0
here=tests/one-pushed-page
out=$(./$here/check.sh $here/good 2>&1) || { print -r -- "FAIL good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./$here/check.sh $here/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL bad fixture passed"; fail=1 }
for name in PushedPage.swift RawLink.swift RawDestination.swift RawPush.swift OptOut.swift TitledLink.swift; do
  [[ $out == *$name* ]] || { print -r -- "FAIL bad fixture $name was not caught:"; print -r -- "$out"; fail=1 }
done
real=$(./$here/check.sh 2>&1) || { print -r -- "FAIL the app pushes pages that keep the tab bar, so the music bar does not settle into its spot:"; print -r -- "$real" | head -40; fail=1 }
[[ $fail == 0 ]] && print "ok   every pushed page hides the tab bar through PushedPage (the music bar settles into its spot), and planted raw pushes are caught"
exit $fail
