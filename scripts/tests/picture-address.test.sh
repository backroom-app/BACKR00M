#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
swiftc -o "$tmpdir/picture-address-test" Backroom/Backend/Artwork/PictureAddress.swift scripts/tests/picture-address/main.swift 2>&1 || exit 1
"$tmpdir/picture-address-test" || fail=1
direct=$(grep -nE '\.remote\((url|remote)\)' Backroom/Backend/Artwork/ArtworkCache.swift Backroom/Views/Shared/ArtworkView.swift)
if [[ -n "$direct" ]]; then
  print -r -- "FAIL remote covers are cached by their exact address, so a cover already shown small (a list row) is not shown while the big one (album page, Now Playing) loads; key them by PictureAddress.same(_:):"
  print -r -- "$direct"; fail=1
fi
exit $fail
