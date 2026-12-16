#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
app=Backroom
accessory=$app/Views/Shared/BarAccessory.swift
stack=$app/Core/Shared/BottomStack.swift
grep -q 'static func pinned(covered: Bool, popupOpen: Bool, openProgress: CGFloat) -> Bool' $stack || { print -r -- "FAIL $stack: no BottomStack.pinned(covered:popupOpen:openProgress:), the one rule for when bar accessories stop following the bar (a sheet or Now Playing over it)"; fail=1 }
grep -q 'BottomStack.pinned(covered: BarCover.shared.covered' $accessory || { print -r -- "FAIL $accessory: bar accessories do not ask BottomStack.pinned with BarCover and Now Playing, so the page dots fly up with the bar when a sheet or Now Playing opens (owner, Dec 16)"; fail=1 }
grep -q 'static func settled(live: Lane?, held: Lane?) -> Bool' $stack || { print -r -- "FAIL $stack: no BottomStack.settled(live:held:): after a sheet closes the bar slides back up, and the accessories would ride up with it unless they wait for it to come back to their place"; fail=1 }
grep -q 'BottomStack.settled(live: lane, held: held)' $accessory || { print -r -- "FAIL $accessory: after a sheet or Now Playing closes, the accessory does not wait for the bar to come back (BottomStack.settled) before following it again, so it rides up with the bar"; fail=1 }
grep -q 'BottomStack.lane(live: bar.lane, held: held, holds: holds || pinned || settling)' $accessory || { print -r -- "FAIL $accessory: the accessory's lane is not held while pinned, so it slides with the bar instead of staying put"; fail=1 }
grep -q 'held = holds || pinned || settling ? held : lane' $accessory || { print -r -- "FAIL $accessory: the held lane keeps following the bar while pinned"; fail=1 }
grep -q 'ignoresSafeArea(.keyboard)' $accessory || { print -r -- "FAIL $accessory: a keyboard (New Playlist's name field) lifts the accessories off the bar: their overlay must ignore the keyboard, as the music bar does"; fail=1 }
[[ $fail == 0 ]] && print "ok   bar accessories stay put while a sheet, an alert's keyboard or Now Playing covers the bar, and only fade"
exit $fail
