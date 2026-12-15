#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
pieces=$app/Views/Album/AlbumRowDownloads.swift
hide=$(sed -n '/func hiddenWhile/,/^    }/p' $pieces)
[[ -n $hide ]] || { print "FAIL hiddenWhile is gone from $pieces"; exit 1 }
print -r -- "$hide" | grep -qE '^\s*if ' && { print "FAIL a docked top-bar button is swapped for a new view when it shows, so the top bar reloads it and it zooms in as a second copy (owner #39)"; exit 1 }
print -r -- "$hide" | grep -q 'opacity(' || { print "FAIL hiddenWhile no longer keeps the same view while hidden (owner #39)"; exit 1 }
print -r -- "$hide" | grep -q 'allowsHitTesting(!' || { print "FAIL a hidden docked button still takes taps"; exit 1 }
print "album-dock-same-button ok"
