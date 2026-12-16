#!/bin/zsh
cd "${0:A:h}/../.."
tap=$(awk '/^struct SocialProfileTap: ViewModifier/,/^}/' Backroom/Views/Social/SocialView.swift)
fail=0
if ! print -r -- "$tap" | grep -q 'albumZoomAnchor(id: anchor, in: zoom)' || ! print -r -- "$tap" | grep -q 'zoom.open(id: anchor, title: person.name, page: SocialPageHost(page: page))'; then
  print -r -- "FAIL pressing a person's picture anywhere in Social opens their profile with the Library-to-album zoom and slide-over (owner, Dec 15: any image press)"
  fail=1
fi
if ! print -r -- "$tap" | grep -q 'guard zoomsFromHere, let zoom, zoom.canCover else { return pagePush }'; then
  print -r -- "FAIL a tap in a sheet (or on a name) keeps the sheet's own push, so nothing slides in under an open sheet"
  fail=1
fi
if ! awk '/SocialPersonTitle\(person: person\)$/ { getline; print }' Backroom/Views/Social/SocialInbox.swift | grep -q 'zoomsFromHere: false'; then
  print -r -- "FAIL the reply sheet's top bar opens the profile through the sheet's push"
  fail=1
fi
exit $fail
