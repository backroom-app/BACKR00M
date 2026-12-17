#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
hand=$(grep -rnE 'prefix\(1\)|String\(first\)\.uppercased' Backroom/Views Backroom/Core --include='*.swift' | grep -v -e 'Views/MCUI/' -e 'Views/MusicNP/' -e 'Core/Shared/InitialLetter.swift')
if [[ -n "$hand" ]]; then
  print -r -- "FAIL initial-letter pictures come from the shared InitialPicture (its letter scales with the picture), not a letter made by hand:"
  print -r -- "$hand"
  fail=1
fi
darken=$(awk '/^struct InitialPicture/,/^}/' Backroom/Views/Shared/AvatarImage.swift | grep -c 'Color.black.opacity(InitialLetter.darken)')
if [[ $darken -ne 1 ]] || ! grep -qE 'static let darken: Double = 0\.25$' Backroom/Core/Shared/InitialLetter.swift; then
  print -r -- "FAIL made-up profile pictures (InitialPicture) are 25% darker than their color (owner, Dec 14): one black layer at InitialLetter.darken (0.25) over the fill, under the letter"
  fail=1
fi
exit $fail
