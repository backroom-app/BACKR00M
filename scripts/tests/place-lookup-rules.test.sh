#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
core=$app/Core/History/PlaceLookup.swift
rules=$(cat $core 2>/dev/null)
[[ $rules == *'static func asks(statsOpens: Int, answered: Bool) -> Bool'* && $rules == *'!answered && statsOpens == askOnStatsOpen'* && $rules == *'static let askOnStatsOpen = 2'* ]] \
  || { print -r -- "FAIL the place-name consent is asked the second time Stats opens, never the first and never after an answer (PlaceLookup.asks, Core; owner, Dec 14)"; fail=1 }
[[ $rules == *'static func name(geocoded: String?, bundled: String?, allowed: Bool) -> String?'* ]] \
  || { print -r -- "FAIL which place name a session gets is decided in Core (PlaceLookup.name: Apple's name only while allowed, else the bundled town)"; fail=1 }
[[ $rules == *'static func key(latitude: Double, longitude: Double) -> String'* ]] \
  || { print -r -- "FAIL looked-up names are kept per rounded coordinate (PlaceLookup.key)"; fail=1 }
grep -q 'struct PlaceLookupTests' Tests/BackroomCoreTests/PlaceLookupTests.swift 2>/dev/null || { print -r -- "FAIL PlaceLookup has no tests (Tests/BackroomCoreTests/PlaceLookupTests.swift)"; fail=1 }
exit $fail
