#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/swipe-no-chase-test
swiftc -D DEBUG -o "$out" AppleMusicReplica/Views/Shared/BottomStack.swift AppleMusicReplica/Views/Library/PageDotsPlacement.swift scripts/tests/swipe-no-chase/main.swift 2>&1 || exit 1
"$out" || exit 1
bad=0
for f in AppleMusicReplica/Views/Shared/UniversalButton.swift AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift AppleMusicReplica/Views/Onboarding/Tips.swift; do
  [[ -f $f ]] || { print "FAIL $f is gone; point this test at the file that holds that code now"; bad=1 }
done
grep -q 'dotsMaxX\|setDots(' AppleMusicReplica/Views/Shared/UniversalButton.swift AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift && { print "FAIL the Import audio button still waits for the dots to measure themselves (they chase each other mid-swipe)"; bad=1 }
grep -q 'PageSlideDriver\|BarFollow' AppleMusicReplica/Views/Onboarding/Tips.swift && { print "FAIL the dots and button still re-measure the music bar every frame instead of one system-eased move"; bad=1 }
[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back"
exit $bad
