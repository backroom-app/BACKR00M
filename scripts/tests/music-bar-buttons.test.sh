#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
buttons=$(awk '/^private struct PopupBarButtons/ {on=1} on {print} on && /^}/ {exit}' Backroom/Views/NowPlaying/PopupBar.swift)
[[ -n $buttons ]] || { print "PopupBarButtons is gone from PopupBar.swift"; exit 1 }
[[ $buttons == *'Image(icon:'* ]] && { print "The music bar's play/pause and forward use Image(icon:): a hand-drawn image placed straight in a bar draws blank, so the buttons vanish (owner, Dec 12). Use Image(barIcon:), drawn white like the top-bar buttons"; fail=1 }
[[ $(print -r -- "$buttons" | grep -c 'Image(barIcon:') -ge 2 ]] || { print "the music bar's play/pause and forward are drawn with Image(barIcon:)"; fail=1 }
exit $fail
