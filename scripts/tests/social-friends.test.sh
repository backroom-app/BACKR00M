#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
plus=$tmpdir/plus-safe.swift
{ echo "import Foundation"; sed -n '/^extension URLComponents {/,/^}/p' AppleMusicReplica/Backend/Search/SearchProvider.swift; } > "$plus"
swiftc -o "$tmpdir/social-friends-test" AppleMusicReplica/Backend/Create/SocialFriends.swift "$plus" scripts/tests/social-friends/main.swift 2>&1 || exit 1
"$tmpdir/social-friends-test"
