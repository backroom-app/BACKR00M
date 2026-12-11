#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
hand=$(grep -rnE 'prefix\(1\)|String\(first\)\.uppercased' Backroom/Views Backroom/Core --include='*.swift' | grep -v -e 'Views/MCUI/' -e 'Views/Shared/InitialLetter.swift')
if [[ -n "$hand" ]]; then
  print -r -- "FAIL initial-letter pictures come from the shared InitialPicture (its letter scales with the picture), not a letter made by hand:"
  print -r -- "$hand"
  fail=1
fi
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/initial-letter-test" Backroom/Views/Shared/InitialLetter.swift Backroom/Core/Shared/Design.swift scripts/tests/initial-letter/main.swift 2>&1 || exit 1
"$tmpdir/initial-letter-test" || fail=1
exit $fail
