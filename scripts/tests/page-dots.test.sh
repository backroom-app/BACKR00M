#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/page-dots-test
swiftc -D DEBUG -o "$out" Backroom/Views/Library/HomePage.swift Backroom/Views/Shared/BottomStack.swift Backroom/Views/Shared/Design.swift Backroom/Views/Library/PageDotsPlacement.swift scripts/tests/page-dots/main.swift 2>&1 || exit 1
"$out" || exit 1
toolbar=$(awk '/struct LibraryTrailingToolbar/ { inside = 1 } inside && /^}/ { inside = 0 } inside' Backroom/Views/Library/LibraryView.swift)
if print -r -- "$toolbar" | grep -q 'ToolbarItemGroup'; then
  print "FAIL Library's top-right buttons share one ToolbarItemGroup, which joins Social's search and picture into one glass: give each its own ToolbarItem"
  exit 1
fi
if ! print -r -- "$toolbar" | grep -q 'ToolbarSpacer(.fixed' || ! print -r -- "$toolbar" | grep -q 'sharedBackgroundVisibility(.hidden)'; then
  print "FAIL Social's picture must be split from the search button (ToolbarSpacer) and drawn with no glass of its own (sharedBackgroundVisibility(.hidden))"
  exit 1
fi
print "ok   each top-right button has its own glass; Social's picture has none"
if ! grep -q 'PageDotsPlacement.activeDot' Backroom/Views/Stats/StatsPageDots.swift; then
  print "FAIL the page dots switch the bright dot when the page changes: slide it with the swipe (PageDotsPlacement.activeDot)"
  exit 1
fi
print "ok   the bright page dot slides with the swipe"
