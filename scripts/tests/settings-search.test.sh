#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
view=$app/Views/Settings/BackendSettingsView.swift
fail=0
if ! grep -q '\.searchable(text: \$query' $view || ! grep -q 'enum SettingsSearch' $view || ! grep -q 'if shows("General")' $view; then
  print -r -- "FAIL Settings home keeps its search field above its groups, and searching narrows the pages to the ones holding that setting (owner, Dec 7: search + groups, account card on top)"
  fail=1
fi
if ! grep -q 'Toggle("Play Clean Versions"' $view || ! grep -q 'CleanSongs.playAll(clean: on)' $view; then
  print -r -- "FAIL Settings has one switch between clean and explicit songs (owner, Dec 11: just add a toggle)"
  fail=1
fi
exit $fail
