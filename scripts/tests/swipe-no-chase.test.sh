#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/swipe-no-chase-test
swiftc -D DEBUG -o "$out" Backroom/Views/Shared/BottomStack.swift Backroom/Views/Shared/Design.swift Backroom/Views/Library/PageDotsPlacement.swift scripts/tests/swipe-no-chase/main.swift 2>&1 || exit 1
"$out" || exit 1
bad=0
for f in Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Onboarding/Tips.swift; do
  [[ -f $f ]] || { print "FAIL $f is gone; point this test at the file that holds that code now"; bad=1 }
done
grep -q 'dotsMaxX\|setDots(' Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift && { print "FAIL the Import audio button still waits for the dots to measure themselves (they chase each other mid-swipe)"; bad=1 }
grep -q 'PageSlideDriver\|BarFollow' Backroom/Views/Onboarding/Tips.swift && { print "FAIL the dots and button still re-measure the music bar every frame instead of one system-eased move"; bad=1 }
grep -qE 'FloatingButtonFrame|FloatingLift' Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Shared/UniversalButton.swift && { print "FAIL the dots still read another bottom-row button's frame, so the two can chase each other"; bad=1 }
[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back"
exit $bad
