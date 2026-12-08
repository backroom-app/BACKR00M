#!/bin/zsh
cd "${0:A:h}/../.."
exempt=(AppleMusicReplica/Views/Album/AlbumActionRow.swift AppleMusicReplica/Views/Search/SearchView.swift)
bad=0
for f in $(grep -rl '\.pageSwipe(pageCount' AppleMusicReplica/Views); do
  (( ${exempt[(Ie)$f]} )) && continue
  grep -q 'ScrollView' $f || continue
  grep -q 'tabBarFollowsShownPage' $f || { print "FAIL: $f swipes between scrolling pages without tabBarFollowsShownPage, so the music bar can't shrink on scroll"; bad=1 }
done
(( bad )) && exit 1
print "tab-bar-follows-page: ok"
