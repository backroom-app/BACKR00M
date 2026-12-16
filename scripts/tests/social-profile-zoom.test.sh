#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
zoom=$app/Views/Social/SocialZoom.swift
if [[ ! -f $zoom ]] || ! grep -q 'albumZoomAnchor(id: SocialZoom.anchor(person), in: zoom, side: side)' $zoom || ! grep -q 'zoom.open(id: SocialZoom.anchor(person), title: person.name, page: SocialPageHost(page: page))' $zoom; then
  print -r -- "FAIL a profile opens from its picture with the album page's own zoom (AlbumZoomGrid: albumZoomAnchor on the picture, open(id:title:page:)), no second transition (owner, Dec 14)"
  fail=1
fi
hand=$(grep -rnE 'preferredTransition|navigationTransition|matchedTransitionSource' Backroom/Views/Social --include='*.swift')
if [[ -n $hand ]]; then
  print -r -- "FAIL Social pages open and close only through the album page's zoom (AlbumZoomGrid), not a transition of their own:"
  print -r -- "$hand"
  fail=1
fi
me=$(awk '/^struct SocialMeButton/,/^}/' Backroom/Views/Social/SocialProfile.swift)
if ! print -r -- "$me" | grep -q '\.socialZoomAnchor(me, side: TopBarSize.glass)' || ! print -r -- "$me" | grep -q '\.opensProfileWithZoom(me, page: \.me)'; then
  print -r -- "FAIL the Social top-bar picture opens your profile with the album zoom from that picture"
  fail=1
fi
if ! grep -q 'environment(\\.socialZoom, zoomGrid)' Backroom/Views/Library/LibraryView.swift; then
  print -r -- "FAIL the Library's own zoom grid (the one album tiles use) is handed to Social as socialZoom"
  fail=1
fi
if ! awk '/^struct SocialPageHost/,/^}/' Backroom/Views/Social/SocialView.swift | grep -q 'albumPageDestination(item: \$next)'; then
  print -r -- "FAIL a Social page opened by the zoom pushes its next page like an album page does (albumPageDestination)"
  fail=1
fi
exit $fail
