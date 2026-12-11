#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -swift-version 6 -D DEBUG -o $tmpdir/screen-pictures Backroom/Debug/ScreenPictureBook.swift Backroom/Debug/ScreenFacts.swift scripts/tests/screen-pictures/main.swift 2>&1 || exit 1
$tmpdir/screen-pictures
