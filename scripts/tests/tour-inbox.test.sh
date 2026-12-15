#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
tour=$app/Views/Onboarding/Tour.swift
fail=0
steps=$(awk '/static var all: \[TourStep\]/,/^    }$/' $tour)
print -r -- "$steps" | grep -q 'HomePage.shown.contains(.social)' || { print -r -- "FAIL the tour has no Social and Inbox step for builds that show Social (Bug list round 2 #68)"; fail=1 }
print -r -- "$steps" | grep -q 'Pull down on Social' || { print -r -- "FAIL the tour does not say Inbox opens by pulling down on Social"; fail=1 }
print -r -- "$steps" | grep -q 'tap the Library tab while on Social' || { print -r -- "FAIL the tour does not say tapping the Library tab on Social opens Inbox"; fail=1 }
[[ $fail -eq 0 ]] && print "tour inbox step: ok"
exit $fail
