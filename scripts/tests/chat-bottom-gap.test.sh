#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
page=$(awk '/^struct SocialChatPage/,/^}/' Backroom/Views/Social/SocialChatPage.swift)
if ! print -r -- "$page" | grep -q '\.floatingRowOverContent { composer }'; then
  print -r -- "FAIL the chat's message bar docks like every bar row (.floatingRowOverContent: the BottomStack lane, the list scrolling under it), never a band of empty page between the bubbles and the tab bar (owner, Dec 16)"
  fail=1
fi
if print -r -- "$page" | grep -qE 'safeAreaInset\(edge: \.bottom\) \{ composer \}|\.padding\(\.bottom, Design\.Space\.m\)|\.padding\(\.vertical, Design\.Space\.l\)'; then
  print -r -- "FAIL the chat's message list and bar set no gap of their own under them; BottomStack places them (owner, Dec 16)"
  fail=1
fi
ext=$(awk '/func floatingRowOverContent/,/^    }/' Backroom/Views/Shared/UniversalButton.swift)
if ! print -r -- "$ext" | grep -q 'FloatingBottomRow(contentEndsAbove: false'; then
  print -r -- "FAIL floatingRowOverContent goes through FloatingBottomRow with the scroll-content room"
  fail=1
fi
exit $fail
