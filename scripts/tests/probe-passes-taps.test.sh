#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
probe=$(awk '/^struct TabBarControllerProbe/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/Shared/TabBarStripBlocker.swift)
make=$(print -r -- "$probe" | awk '/func makeUIView/ {on=1} on {print} on && /^    }/ {exit}')
[[ $make == *'isUserInteractionEnabled = false'* ]] || { print "TabBarControllerProbe is a full-size view that takes taps: after the album Edit panel closes, the album page can't be pressed (owner, Dec 12). Its view must let touches through (isUserInteractionEnabled = false)"; fail=1 }
exit $fail
