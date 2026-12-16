#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
social=$probe_root/Backroom/Views/Social
fail=0
tap=$(awk '/^struct SocialProfileTap: ViewModifier/,/^}/' $social/SocialView.swift)
if ! print -r -- "$tap" | grep -q 'var anchorID: String?' || ! print -r -- "$tap" | grep -q 'private var anchor: String { anchorID ?? ownAnchor }' \
  || ! print -r -- "$tap" | grep -q 'if zoomsFromHere, marksAnchor, let zoom {'; then
  print -r -- "FAIL a profile tap can fly from another view's picture (SocialProfileTap anchorID), the album page's zoom, so a name opens the profile out of its avatar"
  fail=1
fi
row=$(awk '/^struct SocialChatRow: View/,/^}/' $social/SocialView.swift)
if print -r -- "$row" | grep -q 'zoomsFromHere: false)' || [[ $(print -r -- "$row" | grep -c 'opensProfile(chat.person.*anchor: anchor[,)]') -lt 2 ]]; then
  print -r -- "FAIL in Messages, tapping a chat's picture or name opens the profile with the album page's zoom out of that picture, never a plain push (owner, Dec 16: \"When I open profile from messages it doesn't animate like library > album view\")"
  fail=1
fi
friend=$(awk '/^struct InboxFriendRow: View/,/^}/' $social/InboxNoticeRows.swift)
if [[ $(print -r -- "$friend" | grep -c 'opensProfile(person.*anchor: anchor[,)]') -lt 2 ]]; then
  print -r -- "FAIL an Inbox friend row opens the profile out of its avatar (picture and name), like the album page's zoom"
  fail=1
fi
exit $fail
