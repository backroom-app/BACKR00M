#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
grep -q "static func isPage(_ screen: String, shownIn" Backroom/Debug/ScreenPictureBook.swift || { print -r -- "FAIL ScreenPictureBook has no isPage(_:shownIn:appWindow:), so the keyboard's own screens appearing take a picture each (Search close swipe freeze)"; exit 1 }
swiftc -swift-version 6 -D DEBUG -o $tmpdir/screen-pictures Backroom/Debug/ScreenPictureBook.swift Backroom/Debug/ScreenFacts.swift scripts/tests/screen-pictures/main.swift 2>&1 || exit 1
$tmpdir/screen-pictures || exit 1
awk '/private static func take\(\)/,/^    }$/' Backroom/Debug/ScreenPictures.swift | grep -q 'TouchLog.log(String(format: "screen picture held the main thread' || { print -r -- "FAIL a screen picture does not log how long it held the main thread (Screen pictures: measure it on the phone)"; exit 1 }
awk '/func screenPicturesViewDidAppear/,/^    }$/' Backroom/Debug/ScreenPictures.swift | grep -q 'ScreenPictures.screenChanged(self)' || { print -r -- "FAIL a screen that appears does not say which screen it is, so the keyboard's screens take pictures (Search close swipe freeze)"; exit 1 }
awk '/static func screenChanged/,/^    }$/' Backroom/Debug/ScreenPictures.swift | grep -q "ScreenPictureBook.isPage(String(describing: type(of: screen)), shownIn:" || { print -r -- "FAIL screenChanged does not ask ScreenPictureBook.isPage, so the keyboard's screens take pictures (Search close swipe freeze)"; exit 1 }
