#!/bin/zsh
cd "${0:A:h}/../.."
bad=0
for f in Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Onboarding/Tips.swift; do
  [[ -f $f ]] || { print "FAIL $f is gone; point this test at the file that holds that code now"; bad=1 }
done
grep -q 'dotsMaxX\|setDots(' Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Stats/RadioView.swift Backroom/Views/Stats/StatsPageDots.swift && { print "FAIL the Import audio button still waits for the dots to measure themselves (they chase each other mid-swipe)"; bad=1 }
grep -q 'PageSlideDriver\|BarFollow' Backroom/Views/Onboarding/Tips.swift && { print "FAIL the dots and button still re-measure the music bar every frame instead of one system-eased move"; bad=1 }
grep -qE 'FloatingButtonFrame|FloatingLift' Backroom/Views/Stats/StatsPageDots.swift Backroom/Views/Shared/UniversalButton.swift && { print "FAIL the dots still read another bottom-row button's frame, so the two can chase each other"; bad=1 }
update=$(awk '/private func update\(/ { on = 1 } on { print } on && /^    }/ { exit }' Backroom/Views/Onboarding/Tips.swift)
if ! print -r -- "$update" | grep -q 'withAnimation(BottomStack.follow(motion, placed: lane)' || [[ $(print -r -- "$update" | grep -cE '(frame|lane) = ') -gt 1 ]]; then
  print "FAIL the music bar's new place reaches the dots and the row in more than one way, some of them without animation (a snap): set it once, inside withAnimation(BottomStack.follow(motion, placed: lane) ...)"
  bad=1
fi
grep -qE 'Timer\(|DispatchQueue\.main\.async' Backroom/Views/Onboarding/Tips.swift && { print "FAIL the music bar's place is polled or read again on a later turn: read it when the bar or tab bar moves (layer observation) and follow with the bar's own move (BarMotion)"; bad=1 }
[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back"
exit $bad
