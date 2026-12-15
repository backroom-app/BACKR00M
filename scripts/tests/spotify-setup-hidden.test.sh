#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
view=$app/Views/Settings/BackendSettingsView.swift
section=$(awk '/private var spotifySection: some View/ { on = 1 } on { print } on && /^    }$/ { exit }' $view)
fail=0
if ! print -r -- "$section" | grep -q 'if showsSpotifyFields' || print -r -- "$section" | grep -q 'TextField("Client ID"'; then
  print -r -- "FAIL Credentials shows no Spotify client fields until Spotify is set up (owner, Dec 9: why is there a Spotify sign-in if I never used it)"
  fail=1
fi
if ! print -r -- "$section" | grep -q 'Set Up Spotify Ranking' || ! print -r -- "$section" | grep -q 'off until you set it up'; then
  print -r -- "FAIL in its place one Set Up button, with the reason it is there and what it does"
  fail=1
fi
exit $fail
