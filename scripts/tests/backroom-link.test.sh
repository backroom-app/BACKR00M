#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/backroom-link-test" Backroom/Backend/Create/BackroomLink.swift scripts/tests/backroom-link/main.swift 2>&1 || exit 1
"$tmpdir/backroom-link-test"
