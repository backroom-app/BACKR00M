#!/bin/zsh
cd "${0:A:h}/../.."
about=$(sed -n '/var aboutFooter: some View {/,/^    }$/p' Backroom/Views/Artist/OnlineArtistView+About.swift)
[[ -n $about ]] || { print "aboutFooter not found in OnlineArtistView+About.swift (moved? update this test)"; exit 1 }
fail=0
print -r -- "$about" | grep -q 'Button { showFullBio.toggle() }' && { print "About opens only from its MORE button (owner, Dec 11: any tap on About expands it)"; fail=1 }
print -r -- "$about" | grep -q 'contentShape(Rectangle())' || { print "About's empty space doesn't take taps"; fail=1 }
print -r -- "$about" | grep -q 'onTapGesture {.*showFullBio.toggle()' || { print "tapping About doesn't expand it"; fail=1 }
exit $fail
