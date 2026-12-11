#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
graph=$app/Views/Stats/StatsGraph.swift
rule=$app/Core/Stats/StatsGraphHold.swift
fail=0
grep -qE 'LongPressGesture\(|DragGesture\(' $graph && { print -r -- "FAIL the graph hold is a SwiftUI gesture inside the page's scroll view, which loses the finger as soon as it slides"; fail=1 }
grep -qF 'UILongPressGestureRecognizer()' $graph || { print -r -- "FAIL the graph hold is not one UIKit long press (it keeps the finger once it begins, so the scroll view and the page swipe stay out)"; fail=1 }
grep -qE 'case \.began, \.changed: moved\(' $graph || { print -r -- "FAIL sliding the held finger does not move the card"; fail=1 }
grep -qF 'StatsGraphHold.bar(at:' $graph || { print -r -- "FAIL the held bar is not picked by StatsGraphHold.bar"; fail=1 }
grep -qF 'StatsGraphHold.cardLeft(' $graph || { print -r -- "FAIL the card is not placed by StatsGraphHold.cardLeft"; fail=1 }
grep -qF 'ReorderLock.held = true' $graph || { print -r -- "FAIL the page swipe can start while the graph is held"; fail=1 }
[[ -f $rule ]] || { print -r -- "FAIL there is no Foundation-only graph hold rule at $rule"; exit 1 }
grep -vE '^import Foundation$|^$' $rule | grep -q '^import ' && { print -r -- "FAIL StatsGraphHold.swift imports more than Foundation"; fail=1 }
exit $fail
