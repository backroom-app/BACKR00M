#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail() { print -r -- "FAIL $1"; exit 1 }
defaults=$app/Core/Modules/DefaultModules.swift
moves=$app/Core/Modules/ModuleMoves.swift
for name in import scrobble covers; do
  grep -qF "https://raw.githubusercontent.com/backroom-app/$name/main/modules/$name.js" $moves || fail "ModuleMoves has no address for the $name module in backroom-app/$name"
  [[ -f modules/$name/modules/$name.js ]] || fail "modules/$name/modules/$name.js is gone, so backroom-app/$name has nothing to publish"
done
grep -q 'static let later = \[' $defaults || fail "DefaultModules has no list of defaults added for new installs only (owner, Dec 16: Import, Scrobbling and Cover Art on by default)"
later=$(awk '/static let later = \[/,/\]/' $defaults)
for id in backroom-import backroom-scrobble backroom-covers; do
  print -r -- "$later" | grep -q "\"$id\"" || fail "$id is not a default for new installs"
  grep -q "id: '$id'" modules/*/modules/*.js || fail "no module in modules/ names itself $id"
done
grep -q 'static let laterMark' $defaults || fail "DefaultModules cannot tell a record written by this build from an older build's, so existing phones would get the new defaults"
print "default-modules-later: ok"
