#!/bin/zsh
cd "${0:A:h}/../.."
here=scripts/tests/tip-anchor-one-path
TIP_ANCHOR_BASELINE=/dev/null zsh scripts/tip-anchor-one-path.sh $here/good >/dev/null || { print "the guard stops a tip that goes through anchoredTip"; exit 1 }
TIP_ANCHOR_BASELINE=/dev/null zsh scripts/tip-anchor-one-path.sh $here/bad >/dev/null && { print "the guard lets a bare popoverTip through"; exit 1 }
zsh scripts/tip-anchor-one-path.sh || exit 1
[[ -s scripts/tip-anchor-one-path.baseline ]] && { print "FAIL: tips still bypass anchoredTip:"; cat scripts/tip-anchor-one-path.baseline; exit 1 }
exit 0
