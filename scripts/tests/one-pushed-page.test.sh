#!/bin/zsh
cd "${0:A:h}/.."
fail=0
here=tests/one-pushed-page
out=$(./$here/check.sh $here/good 2>&1) || { print -r -- "FAIL good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./$here/check.sh $here/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL bad fixture passed"; fail=1 }
for name in PushedPage.swift RawLink.swift RawDestination.swift RawPush.swift OptOut.swift TitledLink.swift SheetHeights.swift ArrowPopover.swift BareSheet.swift BareCover.swift BarePresent.swift BarCover.swift; do
  [[ $out == *$name* ]] || { print -r -- "FAIL bad fixture $name was not caught:"; print -r -- "$out"; fail=1 }
done
real=$(./$here/check.sh 2>&1) || { print -r -- "FAIL the app pushes pages that keep the tab bar, or presents sheets, popovers or covers the music bar, tab bar or bar accessories show through:"; print -r -- "$real" | head -40; fail=1 }
[[ $fail == 0 ]] && print "ok   every pushed page hides the tab bar through PushedPage (the music bar settles into its spot), every sheet, popover and cover hides the music bar, tab bar and accessories through BarCover, and planted raw pushes and bare presentations are caught"
exit $fail
