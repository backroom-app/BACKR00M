#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
settings=$app/Views/Social/SocialSettings.swift
search=$app/Views/Social/SocialSchoolSearch.swift
fail=0
for name in "Friend requests" "Messages from"; do
  block=$(awk -v n="Picker(\"$name\"" 'index($0, n) { on = 1 } on { print } on && /pickerStyle|settingsMenuPicker/ { exit }' $settings)
  if ! print -r -- "$block" | grep -qE 'pickerStyle\(\.menu\)|settingsMenuPicker\(\)'; then
    print -r -- "FAIL $name has under 5 choices, so it opens as a menu in place, not a page (owner, Dec 15)"
    fail=1
  fi
done
if grep -q 'SocialSample\.schools\|SocialSample\.school\b' $settings; then
  print -r -- "FAIL the School setting picks from real search results, not the sample placeholders (owner, Dec 15)"
  fail=1
fi
if ! grep -q 'SocialSchoolSearchPage(school: \$school)' $settings || [[ ! -f $search ]] ||
   ! grep -q 'MKLocalSearchCompleter' $search || ! grep -q 'SchoolSearch.rows(' $search || ! grep -q '\.searchable(' $search; then
  print -r -- "FAIL School opens a page that searches real schools as you type (Apple Maps school places, ranked by SchoolSearch) with the system search bar"
  fail=1
fi
if grep -q 'socialPageTitle(SocialSample.school' $app/Views/Social/SocialProfile.swift || ! grep -q 'SocialSchoolName.shown' $app/Views/Social/SocialProfile.swift; then
  print -r -- "FAIL the school pages are titled with the school you picked, not a sample name"
  fail=1
fi
exit $fail
