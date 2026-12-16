#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
plus=$tmpdir/plus-safe.swift
{ echo "import Foundation"; sed -n '/^extension URLComponents {/,/^}/p' Backroom/Backend/Search/SearchProvider.swift; } > "$plus"
swiftc -o "$tmpdir/social-people-decode-test" Backroom/Backend/Create/SocialFriends.swift "$plus" scripts/tests/social-people-decode/main.swift 2>&1 || exit 1
"$tmpdir/social-people-decode-test"
