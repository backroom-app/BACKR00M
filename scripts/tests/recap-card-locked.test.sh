#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
inbox=$app/Views/Social/SocialInbox.swift
fail=0
if ! grep -q 'onTapGesture { if SocialSample.recap.card.isReady { openRecap() } }' $inbox; then
  print -r -- "FAIL a recap that is not ready yet does not open (owner, Dec 15: locked state)"
  fail=1
fi
card=$(awk '/^struct SocialRecapCard: View/,/^}/' $inbox)
if ! print -r -- "$card" | grep -q 'recap.card.isReady ? "See your album of the week" : "Come back when it'"'"'s ready"'; then
  print -r -- "FAIL a locked recap card does not offer to open: it says to come back when it is ready, with no arrow"
  fail=1
fi
if ! grep -q 'scaleEffect(focusingRecap ?' $inbox || ! grep -q 'shadow(color: .black.opacity(focusingRecap ?' $inbox; then
  print -r -- "FAIL while the screen dims for a ready recap, the recap card lifts above it"
  fail=1
fi
exit $fail
