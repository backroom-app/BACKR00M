#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
hand=$(grep -rnE 'prefix\(1\)|String\(first\)\.uppercased' Backroom/Views Backroom/Core --include='*.swift' | grep -v -e 'Views/MCUI/' -e 'Core/Shared/InitialLetter.swift')
if [[ -n "$hand" ]]; then
  print -r -- "FAIL initial-letter pictures come from the shared InitialPicture (its letter scales with the picture), not a letter made by hand:"
  print -r -- "$hand"
  fail=1
fi
exit $fail
