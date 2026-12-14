#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
core=$app/Core/Shared/ChatGap.swift
if [[ ! -f $core ]] || ! grep -q 'static func above(fromMe: Bool, after previous: Bool?, gap: CGFloat) -> CGFloat' $core; then
  print -r -- "FAIL the gap above a chat message comes from ChatGap.above(fromMe:after:gap:) in Core: twice the gap when the sender changes, the same gap otherwise (owner, Dec 14)"
  fail=1
fi
page=$(awk '/^struct SocialChatPage/,/^}/' Backroom/Views/Social/SocialChatPage.swift)
if ! print -r -- "$page" | grep -q 'LazyVStack(spacing: 0)' || ! print -r -- "$page" | grep -q 'ChatGap.above(fromMe: message.fromMe, after: '; then
  print -r -- "FAIL the chat list spaces its rows only through ChatGap.above (LazyVStack(spacing: 0), each row padded by it)"
  fail=1
fi
exit $fail
