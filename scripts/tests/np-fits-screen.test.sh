#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
f=$app/Views/NowPlaying/NowPlayingView.swift
fail=0
body=$(awk '/^    var body: some View \{$/ { inside = 1 } inside { print } inside && /\.ignoresSafeArea\(\)$/ { exit }' "$f")
if ! print -r -- "$body" | grep -qE '\.frame\(minHeight: 0, maxHeight: \.infinity, alignment: \.top\)$'; then
  print -r -- "FAIL: Now Playing's column must keep the screen's height (.frame(minHeight: 0, maxHeight: .infinity, alignment: .top) in NowPlayingView.body). A column taller than the screen otherwise grows the frame, the screen centers it, the backdrop ends above the bottom edge (black line) and open comments slide off the top."
  fail=1
fi
if print -r -- "$body" | grep -qE '\.frame\(maxHeight: \.infinity, alignment: \.top\)$'; then
  print -r -- "FAIL: NowPlayingView.body still sizes its column with .frame(maxHeight: .infinity, alignment: .top), which grows past the screen."
  fail=1
fi
[[ $fail -eq 0 ]] && print "np-fits-screen: ok"
exit $fail
