#!/bin/zsh
cd "${0:A:h}/../.."
fixtures=scripts/tests/menu-icons
app=Backroom
fail() { print -r -- "$1"; exit 1 }

out=$(python3 scripts/menu-icons.py $fixtures/good) || fail "menu-icons flags the good fixture:
$out"
out=$(python3 scripts/menu-icons.py $fixtures/bad) && fail "menu-icons passes the bad fixture"
for f in NoIcon.swift Submenu.swift TypeItem.swift Helper.swift TopBar.swift UIKitMenu.swift; do
  print -r -- "$out" | grep -q "$f" || fail "menu-icons misses $f:
$out"
done

chrome=$app/Views/Shared/ToolbarChrome.swift
grep -q 'init(menuIcon name: String' $chrome || fail "Image(menuIcon:) is missing from ToolbarChrome.swift"
grep -A6 'init(menuIcon name: String' $chrome | grep -q 'UIGraphicsImageRenderer' || fail "Image(menuIcon:) must draw the hand-drawn symbol ahead, like the top-bar buttons (a hand-drawn symbol put straight into a top-bar menu draws blank)"

out=$(python3 scripts/menu-icons.py) || fail "$out"
print "menu-icons: ok"
