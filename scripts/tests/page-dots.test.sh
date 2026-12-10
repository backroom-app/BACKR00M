#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/page-dots-test
swiftc -D DEBUG -o "$out" Backroom/Views/Library/HomePage.swift Backroom/Views/Shared/BottomStack.swift Backroom/Views/Shared/Design.swift Backroom/Views/Library/PageDotsPlacement.swift scripts/tests/page-dots/main.swift 2>&1 || exit 1
"$out"
