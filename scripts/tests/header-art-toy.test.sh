#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
toy=$(cat Backroom/Views/Album/HeaderArtToy.swift 2>/dev/null)
artwork=$(awk '/func artwork\(light: Bool\)/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Views/Album/AlbumDetailView+Header.swift)
[[ $artwork == *'.modifier(HeaderArtToy(enabled: !light'* ]] || { print -r -- "The album and playlist page's header art (AlbumDetailView artwork, not the light page) carries HeaderArtToy"; fail=1 }
uses=$(grep -rl 'HeaderArtToy(' Backroom '--include=*.swift' | grep -v 'Views/Album/HeaderArtToy.swift' | grep -v 'AlbumDetailView+Header.swift')
[[ -z $uses ]] || { print -r -- "HeaderArtToy is only for the one header art of an album or playlist page, never lists, grids or artist pages: $uses"; fail=1 }
count=$(grep -o 'TimelineView(' <<< $toy | wc -l | tr -d ' ')
[[ $count == 1 && $toy == *'TimelineView(.animation(paused: toy.resting))'* ]] || { print -r -- "HeaderArtToy runs on one TimelineView that pauses while the art rests"; fail=1 }
[[ $toy == *'toy.advance('* && $toy == *'toy.release('* && $toy == *'toy.hold('* ]] || { print -r -- "HeaderArtToy moves the art only through the Core rule ArtToy (hold, release, advance)"; fail=1 }
[[ $toy == *'accessibilityReduceMotion'* && $toy == *'!reduceMotion ? .all : .subviews'* ]] || { print -r -- "HeaderArtToy takes no touches with Reduce Motion on"; fail=1 }
[[ $toy != *'simultaneousGesture'* && $toy == *'LongPressGesture('*'.sequenced(before: DragGesture('* ]] || { print -r -- "HeaderArtToy picks the art up after a short hold, never a touch-down drag alongside the page's scroll and swipes"; fail=1 }
[[ $fail -eq 0 ]] && print -r -- "ok   header art toy: album and playlist header only, Core physics, one TimelineView, Reduce Motion off"
exit $fail
