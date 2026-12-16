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
if print -r -- "$feed" | grep -q 'SocialInboxArrow()' || grep -q '^struct SocialInboxArrow' Backroom/Views/Social/SocialView.swift; then
  print -r -- "FAIL the Inbox arrow is not drawn in Social's list; it is a top-bar button (owner, Dec 16: it isn't in the toolbar)"
  fail=1
fi
grep -q 'private static let socialTopButtons: \[TopButton\] = \[.inbox, .findFriends, .profile\]' Backroom/Core/Library/HomePage.swift \
  || { print -r -- "FAIL Social's top bar holds the Inbox arrow first, then search and your picture (HomePage.socialTopButtons)"; fail=1 }
buttons=$(awk '/^private struct HomeTopBarButtons/,/^}/' Backroom/Views/Library/LibraryView.swift)
print -r -- "$buttons" | grep -A3 'case .inbox:' | grep -q 'TopBarButton(systemName: SocialInboxState.shared.open ? "chevron.down" : "chevron.up"' \
  || { print -r -- "FAIL the Inbox arrow is a TopBarButton like the others, up to open Inbox and down to go back"; fail=1 }
awk '/private func openTopButton/,/^    }/' Backroom/Views/Library/LibraryView.swift | grep -A3 'case .inbox' | grep -q 'SocialInboxState.shared.toggle()' \
  || { print -r -- "FAIL tapping the Inbox arrow opens or closes Inbox"; fail=1 }
exit $fail
