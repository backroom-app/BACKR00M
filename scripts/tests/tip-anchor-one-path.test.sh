#!/bin/zsh
cd "${0:A:h}/../.."
here=scripts/tests/tip-anchor-one-path
TIP_ANCHOR_BASELINE=/dev/null zsh scripts/tip-anchor-one-path.sh $here/good >/dev/null || { print "the guard stops a tip that goes through anchoredTip"; exit 1 }
TIP_ANCHOR_BASELINE=/dev/null zsh scripts/tip-anchor-one-path.sh $here/bad >/dev/null && { print "the guard lets a bare popoverTip through"; exit 1 }
zsh scripts/tip-anchor-one-path.sh || exit 1
grep -q 'UpNextList.swift' scripts/tip-anchor-one-path.baseline && { print "FAIL the Up Next swipe tip shows through a bare popoverTip, so it points at the row even while the row is off screen (Bug list Dec 11)"; exit 1 }
exit 0
