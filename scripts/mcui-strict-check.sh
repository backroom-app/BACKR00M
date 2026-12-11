#!/bin/zsh
set -uo pipefail
cd "${0:A:h}/.."
snap="${${TMPDIR:-/tmp}:A}/mcui-strict-check"
rm -rf "$snap"; mkdir -p "$snap"
cp Backroom/Views/MCUI/*.swift Backroom/Backend/Support/PrivateSymbol.swift Backroom/Views/Shared/HandIcons.swift scripts/mcui-strict-stubs/*.swift "$snap/"
raw=$(taskpolicy -b xcrun swiftc -emit-sil -wmo -o /dev/null -swift-version 6 -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios26.0 \
  -F Stubs -module-name Backroom -parse-as-library -import-objc-header Backroom/Vitrine/Vitrine-Bridging-Header.h \
  -D DEBUG -D MCUI_LIVE -D MCUI_NEEDS_MCUI -D MCUI_NEEDS_NPVM -D MCUI_APPLE_INTERNAL "$snap"/*.swift 2>&1); rc=$?
out=$(print -r -- "$raw" | grep -E "^/.*error:" | sed "s|$snap/|Backroom/Views/MCUI/|g")
[[ $rc -eq 0 && -z "$out" ]] && exit 0
print -r -- "Now Playing port fails the app's Swift 6 data-race check:"
print -r -- "${out:-$(print -r -- "$raw" | tail -20)}"; exit 1
