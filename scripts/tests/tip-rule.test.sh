#!/bin/zsh
cd "${0:A:h}/../.."
grep -q "showSwipeTip: arrived && isFirstSection && index == 0 && rowsSwipe" Backroom/Views/Album/AlbumDetailView.swift \
  || { print "the swipe-to-delete tip shows on rows that can't be swiped (songs not in the library)"; exit 1 }
grep -q "deleteSwipeAction(enabled: rowsSwipe)" Backroom/Views/Album/AlbumDetailView.swift \
  || { print "the swipe tip and the swipe action don't share one rule"; exit 1 }
grep -q "TipParking.isParked(configuration.tip.id)" Backroom/Views/Onboarding/Tips.swift \
  || { print "a tip hidden because its target scrolled away counts as closed"; exit 1 }
zsh scripts/tip-anchor-one-path.sh || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/tip-rule" Backroom/Views/Onboarding/TipRule.swift scripts/tests/tip-rule/main.swift 2>&1 || exit 1
"$tmpdir/tip-rule" || exit 1
