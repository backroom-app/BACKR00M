#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
about=$(sed -n '/private var aboutFooter/,/^    }/p' $app/Views/Artist/OnlineArtistView.swift)
print -r -- "$about" | grep -A4 'Text(shownBioText)' | grep -q '\.tint(ModSettings.accent)' || { print "FAIL the From Wikipedia link in the artist About is not the app's accent color (owner #40)"; exit 1 }
print "artist-about-link-accent ok"
