#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -swift-version 6 -D DEBUG -o $tmpdir/screen-pictures Backroom/Debug/ScreenPictureBook.swift Backroom/Debug/ScreenFacts.swift scripts/tests/screen-pictures/main.swift 2>&1 || exit 1
$tmpdir/screen-pictures || exit 1
awk '/private static func take\(\)/,/^    }$/' Backroom/Debug/ScreenPictures.swift | grep -q 'TouchLog.log(String(format: "screen picture held the main thread' || { print -r -- "FAIL a screen picture does not log how long it held the main thread (Screen pictures: measure it on the phone)"; exit 1 }
