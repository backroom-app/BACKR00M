#!/bin/zsh
cd "${0:A:h}/../.."
here=scripts/tests/hand-icons-one-path
HAND_ICONS_BASELINE=/dev/null zsh scripts/hand-icons-one-path.sh $here/good >/dev/null || { print "the guard stops icons drawn through HandIcons"; exit 1 }
for f in $here/bad/*.swift; do
  tmp=$(mktemp -d)
  cp $f $tmp/
  HAND_ICONS_BASELINE=/dev/null zsh scripts/hand-icons-one-path.sh $tmp >/dev/null && { rm -rf $tmp; print "the guard lets ${f:t} draw a system symbol or its own hand-drawn picture"; exit 1 }
  rm -rf $tmp
done
HAND_ICONS_BASELINE=/dev/null zsh scripts/hand-icons-one-path.sh $here/bad-back >/dev/null && { print "the guard lets the app keep the system back arrow"; exit 1 }
zsh scripts/hand-icons-one-path.sh || exit 1
