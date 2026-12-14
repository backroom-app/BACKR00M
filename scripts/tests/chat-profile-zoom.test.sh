#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
file=$app/Views/Social/SocialChatPage.swift
title=$(awk '/^struct SocialPersonTitle/,/^}/' $file)
if ! print -r -- "$title" | grep -q '\.socialZoomAnchor(person, side: TopBarSize.glass)'; then
  print -r -- "FAIL the picture in the chat's top bar is the zoom anchor of that person's profile (owner, Dec 14: Messages → profile with the album-view animation)"
  fail=1
fi
if ! awk '/^struct SocialChatPage/,/^}/' $file | grep -q 'SocialPersonTitle(person: person, anchored: true)\.opensProfileWithZoom(person, page: \.person(person, fromChat: true))'; then
  print -r -- "FAIL tapping the chat's top bar opens the profile through the album zoom (opensProfileWithZoom), not a plain push"
  fail=1
fi
exit $fail
