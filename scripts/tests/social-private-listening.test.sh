#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
listening=$(awk '/^enum SocialListening/,/^}/' Backroom/Views/Social/SocialProfile.swift)
if ! print -r -- "$listening" | grep -q 'ListeningShare.sends(sharing: sharingOn'; then
  print -r -- "FAIL what you play reaches friends only after you turn on Share What I'm Playing (ListeningShare.sends; owner: do not automatically publish listening activity)"
  fail=1
fi
grep -q 'Toggle("Share What I'"'"'m Playing"' Backroom/Views/Social/SocialSettings.swift || { print -r -- "FAIL Settings › Social has the Share What I'm Playing switch"; fail=1 }
chat=$(awk '/^struct SocialMessageRow/,/^}/' Backroom/Views/Social/SocialChatPage.swift)
beside=$(print -r -- "$chat" | awk '/HStack\(alignment: \.center/ { on = 1 } on { print }' | head -12)
if ! print -r -- "$beside" | grep -q 'SocialSentSongCard' || ! print -r -- "$beside" | grep -q 'textBubble'; then
  print -r -- "FAIL a song sent in chat sits left of its message, in one row (owner, Dec 8: smaller and left of the text)"
  fail=1
fi
exit $fail
