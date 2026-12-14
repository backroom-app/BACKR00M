#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
page=$(awk '/^struct SocialChatPage/,/^}/' Backroom/Views/Social/SocialChatPage.swift)
if ! print -r -- "$page" | grep -q '\.floatingRowBelowContent { composer }'; then
  print -r -- "FAIL the chat's message bar is placed like Import Audio (.floatingRowBelowContent: one music-bar-to-tab-bar gap above the music bar, its edges) (owner, Dec 14)"
  fail=1
fi
if print -r -- "$page" | grep -qE 'safeAreaInset\(edge: \.bottom\) \{ composer \}|\.padding\(\.bottom, Design\.Space\.m\)'; then
  print -r -- "FAIL the chat's message bar sets no gap of its own under it; BottomStack places it"
  fail=1
fi
exit $fail
