#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/pin-menu-test
{ print -r -- 'import SwiftUI'
  awk '/^struct PinMenuItem/{on=1} on{print} on&&/^}/{exit}' AppleMusicReplica/Views/Library/LibraryPins.swift
} > "$tmpdir/PinMenuItem.swift"
swiftc -parse-as-library -o "$out" AppleMusicReplica/Backend/Library/LibraryPinList.swift "$tmpdir/PinMenuItem.swift" scripts/tests/pin-menu/main.swift 2>&1 || exit 1
"$out"
