#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
social=$app/Views/Social
fail=0
inbox=$(awk '/^struct SocialInbox: View/,/^}/' $social/SocialInbox.swift)
if print -r -- "$inbox" | grep -q 'SocialSample.reactionDays' || ! print -r -- "$inbox" | grep -q 'InboxNoticeRows { day in'; then
  print -r -- "FAIL Inbox lists its reactions and friend rows through InboxNoticeRows, which reads the server's rows, never the samples straight"
  fail=1
fi
rows=$social/InboxNoticeRows.swift
load=$(awk '/    private func load\(\) async \{/,/^    \}/' $rows 2>/dev/null)
if ! print -r -- "$load" | grep -q 'account.inboxNotices()' || ! print -r -- "$load" | grep -q 'InboxNotices.days(notices' \
  || ! print -r -- "$load" | grep -q 'SocialInboxState.shared.heard(notices)' || ! print -r -- "$load" | grep -q 'live = nil'; then
  print -r -- "FAIL signed in, Inbox shows the server's reactions and friend requests by day and hands them to the Inbox count (seen once Inbox opens); signed out or offline it keeps the samples"
  fail=1
fi
if ! awk '/^struct InboxFriendRow/,/^}/' $rows | grep -qE '\.opensProfile\(person(\)|, anchor: anchor, marksAnchor: false\))'; then
  print -r -- "FAIL tapping a friend request or accept row opens that person's profile (Accept lives there)"
  fail=1
fi
service=$(awk '/    func inboxNotices\(\) async throws/,/^    \}/' $app/Backend/Create/CreateService*.swift)
if ! print -r -- "$service" | grep -q 'kind=in.(reaction,friend_request,friend_accept)' || ! print -r -- "$service" | grep -q 'message:messages(sender,reaction,song_title,song_artist)' \
  || ! print -r -- "$service" | grep -q 'inboxActorsAvailable = false'; then
  print -r -- "FAIL Inbox rows are read from notifications with their message, and still read reactions while the server has no actor_id yet (migration 20261215130000 not live)"
  fail=1
fi
exit $fail
