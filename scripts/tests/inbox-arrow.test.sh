#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
arrow=$app/Views/Shared/PagerArrow.swift
if [[ ! -f $arrow ]] || ! grep -q '^struct PagerArrow: View' $arrow; then
  print -r -- "FAIL the album page's swipe arrow is one shared view, PagerArrow (Views/Shared/PagerArrow.swift)"
  fail=1
fi
album=($app/Views/Album/AlbumDetailView*.swift)
if grep -q 'func shelfArrow' $album || ! grep -q 'PagerArrow(icon: "chevron.left")' $album || ! grep -q 'PagerArrow(icon: "chevron.right")' $album; then
  print -r -- "FAIL the album page draws its regular/deluxe arrows with PagerArrow, no arrow of its own"
  fail=1
fi
feed=$(awk '/^struct SocialFeed: View/,/^}/' Backroom/Views/Social/SocialView.swift)
hint=$(awk '/^struct SocialInboxArrow: View/,/^}/' Backroom/Views/Social/SocialView.swift)
first=$(print -r -- "$feed" | awk '/VStack\(alignment: \.leading, spacing: 0\) \{/ { getline; print; exit }')
if [[ $first != *'SocialInboxArrow()'* ]] || print -r -- "$feed" | grep -q 'overlay(alignment: \.top) { SocialInboxArrow() }' || ! print -r -- "$hint" | grep -q 'PagerArrow(icon: "chevron.up")'; then
  print -r -- "FAIL Social shows the album's swipe arrow pointing up to Inbox as the first row of its list, above the notes, so it never sits over content (owner, Dec 15: it sat too low and overlapped)"
  fail=1
fi
if print -r -- "$hint" | grep -qE '\.padding\(\.top|\.offset\('; then
  print -r -- "FAIL the Inbox arrow hangs right under the top bar, with no gap of its own pushing it down (owner, Dec 15: not high enough)"
  fail=1
fi
if ! print -r -- "$hint" | grep -q '\.opacity(chrome\.hidden ? 0 : 1)' || ! print -r -- "$hint" | grep -q 'LibraryChromeState.shared'; then
  print -r -- "FAIL the Inbox arrow fades with the top bar as Social scrolls down (LibraryChromeState.hidden, the same fade as the top bar)"
  fail=1
fi
exit $fail
