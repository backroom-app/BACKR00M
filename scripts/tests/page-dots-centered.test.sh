#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
dots=$app/Views/Stats/StatsPageDots.swift
accessory=$app/Views/Shared/BarAccessory.swift
stack=$app/Core/Shared/BottomStack.swift
drawers=$(grep -rl -e 'pageDot' -e 'PageDots' $app/Views --include='*.swift' | xargs grep -l '\.barAccessory' | grep -v -e "$dots" -e "$accessory")
[[ -z $drawers ]] || { print -r -- "FAIL page dots ride the music bar's lane outside StatsPageDots, so they can skip the screen centering: $drawers"; fail=1 }
grep -q 'barAccessory([^)]*centersOnScreen: true' $dots || { print -r -- "FAIL $dots: the page dots ride the music bar's lane centered on the lane, which an inset bar or a trailing button pushes off the screen's middle (owner, Dec 16): pass centersOnScreen: true"; fail=1 }
grep -q 'centersOnScreen' $accessory && grep -q 'BottomStack.centered(' $accessory || { print -r -- "FAIL $accessory: .barAccessory has no centersOnScreen that pads the accessory evenly around the screen's middle through BottomStack.centered"; fail=1 }
grep -q 'static func centered(' $stack && grep -q 'screenWidth' $stack || { print -r -- "FAIL $stack: no BottomStack.centered(_:page:screenWidth:), the one rule that centers an accessory on the screen inside the bar's lane"; fail=1 }
[[ $fail == 0 ]] && print "ok   the page dots are centered on the screen's middle, inside the music bar's lane, everywhere they show"
exit $fail
