#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
open=$app/Views/Social/SocialPictureOpen.swift
if [[ ! -f $open ]] || ! grep -q 'SocialAvatar(person: shown.person, side: Design.Social.pictureOpenSide)' $open; then
  print -r -- "FAIL tapping the picture on someone's profile opens it at Now Playing's art size (Design.Social.pictureOpenSide), not full screen (owner, Dec 14)"
  fail=1
fi
if ! grep -qE 'static let pictureOpenSide: CGFloat = 342$' Backroom/Core/Shared/Design.swift; then
  print -r -- "FAIL the opened profile picture is as wide as Now Playing's playing art (342, the scrubber's width)"
  fail=1
fi
if [[ -f $open ]] && ! grep -q 'PictureFlight(scale: shown.from.width / side' $open; then
  print -r -- "FAIL the opened picture grows out of the small one and shrinks back into it (PictureFlight from its measured frame), like Instagram"
  fail=1
fi
if ! awk '/^struct SocialProfileHeader/,/^}/' Backroom/Views/Social/SocialProfile.swift | grep -q '\.opensPicture(person)'; then
  print -r -- "FAIL the profile header's picture opens on tap (.opensPicture)"
  fail=1
fi
if ! awk '/^struct SocialProfilePage/,/^}/' Backroom/Views/Social/SocialProfile.swift | grep -q '\.picturesOpen()'; then
  print -r -- "FAIL someone's profile page shows the opened picture over itself (.picturesOpen())"
  fail=1
fi
exit $fail
