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
app=Backroom
tips=$app/Views/Onboarding/Tips.swift
grep -qF 'BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, tabBar: tabBar,' $tips || { print "FAIL MiniBarFrame watches the bar's capsule glass (BarWatch.views(bar: bar, capsule: bar?.musicBarCapsule, ...)): the row is placed from it, so it moving inside a still bar must move the row (review c, guards-3)"; bad=1 }
grep -qF 'watches = layers.flatMap { layer in BarWatch.Fact.allCases.map { observe(layer, $0) } }' $tips || { print "FAIL MiniBarFrame observes every BarWatch.Fact on every watched layer"; bad=1 }
for pair in position:position bounds:bounds transform:transform opacity:opacity hidden:isHidden; do
  grep -qF "case .${pair%%:*}: return layer.observe(\.${pair#*:}) { [weak self] layer, _ in self?.moved(Self.motion(of: layer)) }" $tips || { print "FAIL BarWatch.Fact.${pair%%:*} is observed through the layer's ${pair#*:} and reports the layer's motion (review c, guards-3)"; bad=1 }
done
grep -qF 'BarWatch.motion(among: (layer.animationKeys() ?? []).compactMap { key in layer.animation(forKey: key).map { move(key, $0) } })' $tips || { print "FAIL MiniBarFrame hands BarWatch every animation on the layer and lets it pick the move (review c, tests-3)"; bad=1 }
grep -qF 'withAnimation(BottomStack.follow(motion, placed: lane).map { Self.animation($0) }) {' $tips || { print "FAIL the row moves with the bar's own motion, turned into an animation by MiniBarFrame.animation (review c, tests-4)"; bad=1 }
grep -qF '.interpolatingSpring(mass: mass, stiffness: stiffness, damping: damping, initialVelocity: velocity)' $tips && grep -qF 'case let .curve(x1, y1, x2, y2, seconds): .timingCurve(x1, y1, x2, y2, duration: seconds)' $tips || { print "FAIL MiniBarFrame.animation copies the bar's spring and curve with every value"; bad=1 }
[[ $bad == 0 ]] && print "ok   the dots, the button and the music bar never feed each other back"
exit $bad
