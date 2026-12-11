#!/bin/zsh
cd "${0:A:h}/../.."
fixtures=scripts/tests/menu-icons
app=Backroom
fail() { print -r -- "$1"; exit 1 }

out=$(python3 scripts/menu-icons.py $fixtures/good) || fail "menu-icons flags the good fixture:
$out"
out=$(python3 scripts/menu-icons.py $fixtures/bad) && fail "menu-icons passes the bad fixture"
for f in NoIcon.swift Submenu.swift TypeItem.swift Helper.swift TopBar.swift UIKitMenu.swift TextLine.swift; do
  print -r -- "$out" | grep -q "$f" || fail "menu-icons misses $f:
$out"
done

icons=$app/Views/Shared/HandIcons.swift
grep -q 'init(menuIcon name: String' $icons || fail "Image(menuIcon:) is missing from HandIcons.swift"
grep -A4 'init(menuIcon name: String' $icons | grep -q 'HandIcons.drawn(' || fail "Image(menuIcon:) must draw the hand-drawn symbol ahead through HandIcons.drawn, like the top-bar buttons (a hand-drawn symbol put straight into a top-bar menu draws blank)"
grep -A8 'static func drawn(' $icons | grep -q 'UIGraphicsImageRenderer' || fail "HandIcons.drawn must draw the symbol ahead (UIGraphicsImageRenderer)"

out=$(python3 scripts/menu-icons.py) || fail "$out"
print "menu-icons: ok"
