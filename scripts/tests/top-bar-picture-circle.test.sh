#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
if ! awk '/static func corner\(/,/^    }/' Backroom/Core/Shared/Picture.swift | grep -A1 'case \.topBar:' | grep -q 'return side / 2'; then
  print -r -- "FAIL a profile picture in a top bar is a circle (owner, Dec 14: the one exception to rounded squares): Picture.corner(side, .topBar) is half the side"
  fail=1
fi
if ! grep -q 'Picture.corner(TopBarSize.glass, .topBar)' Backroom/Views/Shared/ToolbarChrome.swift; then
  print -r -- "FAIL the glass behind the Social top-bar picture (topBarPictureGlass) takes the same circle, Picture.corner(TopBarSize.glass, .topBar)"
  fail=1
fi
for file pattern in \
  Backroom/Views/Social/SocialProfile.swift 'SocialAvatar(person: .myself(photo: photo.path), side: TopBarSize.glass, fit: .topBar)' \
  Backroom/Views/Social/SocialChatPage.swift 'SocialAvatar(person: person, side: TopBarSize.glass, fit: .topBar)'; do
  if ! grep -qF -- "$pattern" $file; then
    print -r -- "FAIL $file: its top-bar picture is drawn round ($pattern)"
    fail=1
  fi
done
for file in Backroom/Views/Shared/AvatarImage.swift Backroom/Views/Social/SocialSample.swift; do
  if grep -q '\.picture(side, \.person)' $file; then
    print -r -- "FAIL $file: profile pictures take their shape from the caller's fit (.person, or .topBar in a top bar), not a fixed .person"
    fail=1
  fi
done
exit $fail
