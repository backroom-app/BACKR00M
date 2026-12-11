#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/page-dots-test
swiftc -D DEBUG -o "$out" Backroom/Views/Shared/BottomStack.swift Backroom/Views/Shared/Design.swift Backroom/Views/Library/PageDotsPlacement.swift scripts/tests/page-dots/main.swift 2>&1 || exit 1
"$out" || exit 1
toolbar=$(awk '/struct LibraryTrailingToolbar/ { inside = 1 } inside && /^}/ { inside = 0 } inside' Backroom/Views/Library/LibraryView.swift)
if print -r -- "$toolbar" | grep -qE 'ToolbarItemGroup|ToolbarSpacer'; then
  print "FAIL Library's top-right buttons sit in system toolbar groups, whose glass joins Social's search and picture and swaps at half a swipe: draw them in SlidingTopBarButtons"
  exit 1
fi
if ! print -r -- "$toolbar" | grep -q 'SlidingTopBarButtons(' || ! print -r -- "$toolbar" | grep -q 'sharedBackgroundVisibility(.hidden)'; then
  print "FAIL each page's top-right buttons slide with its title: one top-bar item with no shared glass holding SlidingTopBarButtons, each button with its own glass"
  exit 1
fi
if [[ $(grep -c 'placement: .topBarTrailing' Backroom/Views/Library/LibraryView.swift) -gt 2 ]]; then
  print "FAIL Library has more top-right items than the sliding buttons and the pin checkmark: the bar re-lays out and the big title shifts"
  exit 1
fi
print "ok   each page's top-right buttons slide with its title, each in its own glass, in one item of fixed width"
pages=$(grep -nE 'navigationTitle|navigationBarTitleDisplayMode|\.toolbar *[({]' Backroom/Views/Social/SocialView.swift Backroom/Views/Library/LibraryHome.swift)
if [[ -n $pages ]]; then
  print "FAIL a page inside the Library / Social pager sets the shared top bar's title or items, so the bar re-lays out and the big title shifts while it is on screen:"
  print -r -- "$pages"
  exit 1
fi
print "ok   no page inside the pager touches the shared top bar"
if ! grep -q 'PageDotsPlacement.activeDot' Backroom/Views/Stats/StatsPageDots.swift; then
  print "FAIL the page dots switch the bright dot when the page changes: slide it with the swipe (PageDotsPlacement.activeDot)"
  exit 1
fi
print "ok   the bright page dot slides with the swipe"
dots=$(cat Backroom/Views/Stats/StatsPageDots.swift)
if [[ $dots != *'.mask {'* || $dots != *'dotRow('* ]] || grep -q 'dotShade' Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Library/PageDotsPlacement.swift; then
  print "FAIL the bright page dot shows between the dots while it slides: crop it to the dot circles (.mask { dotRow(...) }) and keep the dim dots whole"
  exit 1
fi
print "ok   the bright page dot shows only inside the dot circles"
if ! grep -q 'PageDotsPlacement.shade(' Backroom/Views/Stats/StatsPageDots.swift || ! grep -q 'PageDotsPlacement.lane(' Backroom/Views/Stats/StatsPageDots.swift; then
  print "FAIL the page dots ride up with Now Playing: fade them with its opening (PageDotsPlacement.shade) and hold their place meanwhile (PageDotsPlacement.lane)"
  exit 1
fi
print "ok   the page dots fade out as Now Playing opens"
