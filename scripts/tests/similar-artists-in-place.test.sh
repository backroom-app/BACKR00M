#!/bin/zsh
cd "${0:A:h}/../.."
similar=$(sed -n '/var similarSection: some View {/,/^    }$/p' Backroom/Views/Artist/OnlineArtistView+Similar.swift)
[[ -n $similar ]] || { print "similarSection not found in OnlineArtistView+Similar.swift (moved? update this test)"; exit 1 }
fail=0
print -r -- "$similar" | grep -q 'sectionHeaderLink\|\(NavigationLink\|PageLink\) {[^}]*AppleCardsSeeAllView\|AppleCardsSeeAllView(' && { print "Similar Artists opens a new page (owner, Dec 11: it expands in place)"; fail=1 }
print -r -- "$similar" | grep -q 'similarExpanded.toggle()' || { print "the Similar Artists title doesn't expand the section"; fail=1 }
print -r -- "$similar" | grep -q 'LazyVGrid' || { print "expanded Similar Artists shows no grid of every artist"; fail=1 }
grep -q 'case circle' Backroom/Views/Artist/AppleSeeAllViews.swift && { print "the old Similar Artists see-all page is still there"; fail=1 }
exit $fail
