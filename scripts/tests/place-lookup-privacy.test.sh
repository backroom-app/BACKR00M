#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
for f in docs/legal/PRIVACY.md website/privacy.html; do
  text=$(tr '\n' ' ' < $f | tr -s ' ')
  [[ $text == *'Your exact location is only sent to Apple if you allow it'* ]] || { print -r -- "FAIL $f says the exact location is only sent to Apple if you allow it (owner, Dec 14)"; fail=1 }
  [[ $text == *'never stored or sent anywhere'* ]] && { print -r -- "FAIL $f still says the location is never sent anywhere, which is no longer true once the Apple lookup is allowed"; fail=1 }
done
grep -qF 'so your location never leaves your iPhone.")' Backroom/Views/Settings/BackendSettingsView.swift && { print -r -- "FAIL the Name Sessions by Place description still says the location never leaves the iPhone; with Apple lookups allowed it does"; fail=1 }
rule=$(grep -F '| Session places are on by default' CLAUDE.md)
[[ $rule == *'PlaceLookup'* && $rule == *'PlaceLookupStore'* && $rule == *'cities1000'* ]] || { print -r -- "FAIL CLAUDE.md's session-places rule names the Apple lookup (PlaceLookup, PlaceLookupStore) and the cities1000 list"; fail=1 }
[[ $rule == *'no `CLGeocoder` or MapKit lookups'* ]] && { print -r -- "FAIL CLAUDE.md still says no CLGeocoder lookups at all"; fail=1 }
exit $fail
