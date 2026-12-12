#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
big=play.fill,pause.fill,backward.fill,forward.fill
python3 scripts/tests/hand-icons-big/wobble.py scripts/handdrawn/outlines.json $app/Assets.xcassets $big scripts/handdrawn/make-symbolsets.py || fail=1
row=$(awk '/private func transportRow/ {on=1} on {print} on && /^    }$/ {exit}' $app/Views/NowPlaying/NowPlayingView.swift)
[[ $(print -r -- "$row" | grep -c 'Image(icon: .*drawnAt:') -eq 3 ]] || { print -r -- "FAIL Now Playing's back, play/pause and forward are drawn big: they use the calm copy (Image(icon:drawnAt:))"; fail=1 }
[[ $fail -eq 0 ]] && print "hand-icons-big: ok"
exit $fail
