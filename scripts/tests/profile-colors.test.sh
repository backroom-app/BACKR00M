#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
hand=$(grep -rnE 'SocialPerson\(name: [^)]*color: Color\(hex:' Backroom/Views)
if [[ -n $hand ]]; then
  print -r -- "$hand"
  print -r -- "FAIL made-up profile pictures take Apple's system colors (ProfileColor), never hand-picked hex values (owner, Dec 15: 'AI colors')"
  fail=1
fi
gray=$(grep -rnE 'SocialPerson\(name: [^)]*color: SocialSample\.me\.color' Backroom/Views)
if [[ -n $gray ]]; then
  print -r -- "$gray"
  print -r -- "FAIL a real person gets their own system color from their id (ProfileColor.of), not everyone the same gray"
  fail=1
fi
grep -q 'case .red: .red' Backroom/Views/Social/SocialSample.swift || { print -r -- "FAIL ProfileColor draws with SwiftUI's system colors"; fail=1 }
exit $fail
