#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
for f in Backroom/Views/Settings/*.swift Backroom/Views/Social/SocialSettings.swift; do
  if awk '/pickerStyle\(\.menu\)/ { getline nxt; if (nxt ~ /\.tint\(\.white\)/) found = 1 } END { exit !found }' $f; then
    print -r -- "FAIL $f: a Settings menu picker shows its value and arrows in system gray (.settingsMenuPicker()), never white (owner, Dec 16)"
    fail=1
  fi
done
grep -q '\.settingsMenuPicker()' Backroom/Views/Social/SocialSettings.swift || { print -r -- "FAIL Settings › Social's pickers use .settingsMenuPicker()"; fail=1 }
def=$(awk '/func settingsMenuPicker\(\)/,/^    }/' Backroom/Views/Settings/SettingRow.swift)
print -r -- "$def" | grep -q 'pickerStyle(.menu)' && print -r -- "$def" | grep -q 'tint(Palette.secondaryText)' \
  || { print -r -- "FAIL .settingsMenuPicker() is a menu picker tinted Palette.secondaryText, the gray of Settings' values"; fail=1 }
exit $fail
