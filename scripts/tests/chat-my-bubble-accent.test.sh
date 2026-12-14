#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
row=$(awk '/^struct SocialMessageRow/,/^}/' Backroom/Views/Social/SocialChatPage.swift)
if ! print -r -- "$row" | grep -q '\.background(message\.fromMe ? ModSettings\.accent : Color\.clear, in: SocialMessageRow\.bubble)'; then
  print -r -- "FAIL my chat bubbles are filled with the app's accent color, like the universal button (ModSettings.accent under the glass) (owner, Dec 14)"
  fail=1
fi
if print -r -- "$row" | grep -q 'Glass.regular.tint(.white'; then
  print -r -- "FAIL my chat bubbles no longer use the white-tinted glass"
  fail=1
fi
exit $fail
