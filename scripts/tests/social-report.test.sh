#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
social=$app/Views/Social
fail=0
if grep -rqn 'Coming in a later build\|SocialSoon\|socialSoonSheet' $social; then
  print -r -- "FAIL Social menus do what they say: no 'Coming in a later build' sheet (owner, Dec 15: Report still said coming in a later build)"
  fail=1
fi
store=$social/SocialReportStore.swift
if [[ ! -f $store ]] || ! grep -q 'SocialReports.adding(' $store || ! grep -q 'SavedFile<\[SocialReport\]>' $store; then
  print -r -- "FAIL a report is filed once (SocialReports.adding, keyed by what was reported) and kept in Social Reports.json until it can be sent"
  fail=1
fi
grep -q 'SocialReportMenu(person: note.person' $social/SocialView.swift || { print -r -- "FAIL holding a friend's note offers Report"; fail=1 }
grep -q 'SocialReportMenu(person: profile.person' $social/SocialProfile.swift || { print -r -- "FAIL a profile's ••• offers Report"; fail=1 }
if ! grep -q 'reports.hides(\$0.person)' $social/SocialView.swift; then
  print -r -- "FAIL someone you reported is hidden from your Social (notes and chats)"
  fail=1
fi
exit $fail
