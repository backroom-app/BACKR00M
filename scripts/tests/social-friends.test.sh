#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
plus=$tmpdir/plus-safe.swift
{ echo "import Foundation"; sed -n '/^extension URLComponents {/,/^}/p' Backroom/Backend/Search/SearchProvider.swift; } > "$plus"
swiftc -o "$tmpdir/social-friends-test" Backroom/Backend/Create/SocialFriends.swift "$plus" scripts/tests/social-friends/main.swift 2>&1 || exit 1
fail=0
"$tmpdir/social-friends-test" || fail=1
grep -q 'SocialListening.signedIn(' Backroom/Views/Social/SocialProfile.swift || { print -r -- "FAIL: ghost mode picked while signed out is never sent after sign-in"; fail=1 }
exit $fail
