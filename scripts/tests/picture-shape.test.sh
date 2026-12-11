#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/picture-shape-test" Backroom/Views/Shared/Picture.swift Backroom/Views/Shared/Design.swift scripts/tests/picture-shape/main.swift 2>&1 || exit 1
"$tmpdir/picture-shape-test"
