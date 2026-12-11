#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
social=$app/Views/Social/SocialView.swift
pager=$app/Views/Shared/SwipePager.swift
bad=0
fail() { print -r -- "FAIL: $1"; bad=1 }
grep -qE 'SwipePager\(count: 2, page: [^,]+, axis: \.vertical[,)]' $social ||
  fail "$social: Social and Inbox switch through the shared SwipePager on the vertical axis (follows the finger, lands by PageSwipeLanding, can be swung back, cancelled and caught mid-slide)"
grep -nE 'onScrollPhaseChange|onScrollGeometryChange|SocialEdgePull' $social | while IFS= read -r line; do
  fail "$social:$line (a pull past the list's edge that switches on release can't follow the finger; use the vertical SwipePager)"
done
grep -qE '\.pageSwipe\(pageCount: count, axis: axis,' $pager || fail "$pager: the pager's swipe ignores its axis"
grep -qE '\.pageSwipeShift\(swipe, side: .+, axis: axis\)' $pager || fail "$pager: pages slide sideways whatever the pager's axis"
grep -qE 'catching: \{ swipe\.sliding \}' $pager || fail "$pager: a page sliding in can't be caught by a drag that starts on a list"
grep -qE 'scrollBounceBehavior\(axis == \.vertical \? \.basedOnSize : \.automatic, axes: \.vertical\)' $pager ||
  fail "$pager: a list that fits on a vertical pager page still bounces, so its scroll view takes the swipe (Inbox scrolls instead of going back to Social)"
(( bad )) && exit 1
print "social-inbox-swipe: ok"
