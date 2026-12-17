#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
sheet=$(awk '/^private struct SocialReplySheet: View/,/^}/' Backroom/Views/Social/SocialInbox.swift)
body=$(print -r -- "$sheet" | awk '/SheetBottomStack \{/,/\} footer: \{/')
footer=$(print -r -- "$sheet" | awk '/\} footer: \{/,/MessageBar\(/')
if print -r -- "$body" | grep -q 'SocialStamp.picks'; then
  print -r -- "FAIL the reactions are not in the sheet's scrolling part, where a half-height sheet cuts them off (owner, Dec 16: you have to scroll to see all reactions)"
  fail=1
fi
print -r -- "$footer" | grep -q 'SocialStampGrid(' || { print -r -- "FAIL every reaction sits in the sheet's footer, above the message bar, always in view"; fail=1 }
grid=$(awk '/^private struct SocialStampGrid: View/,/^}/' Backroom/Views/Social/SocialInbox.swift)
print -r -- "$grid" | grep -q 'count: SocialStamp.picks.count / 2' || { print -r -- "FAIL the reactions fit in two rows across the width (half the picks per row)"; fail=1 }
print -r -- "$grid" | grep -q 'aspectRatio(1' && { print -r -- "FAIL reaction cells are as tall as the emoji, not square, so two rows stay short"; fail=1 }
exit $fail
