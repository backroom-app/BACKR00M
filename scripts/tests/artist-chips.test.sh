#!/bin/zsh
cd "${0:A:h}/../.."
bar=$(sed -n '/^struct ArtistTabBar/,/^}/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
[[ -n $bar ]] || { print "ArtistTabBar not found in LocalArtistCatalogView.swift (moved? update this test)"; exit 1 }
fail=0
print -r -- "$bar" | grep -q 'glassEffect(' || { print "the artist page's section chips are not liquid glass (owner, Dec 11)"; fail=1 }
print -r -- "$bar" | grep -q 'controlBackground' && { print "the artist page's section chips are painted flat gray"; fail=1 }
print -r -- "$bar" | grep -q 'matchedGeometryEffect' || { print "the selected chip's highlight jumps instead of sliding to the new chip (owner, Dec 11)"; fail=1 }
exit $fail
