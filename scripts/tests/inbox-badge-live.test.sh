#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
fail=0
state=$(awk '/^final class SocialInboxState/,/^}/' $app/Views/Social/SocialView.swift)
heard=$(print -r -- "$state" | awk '/    func heard\(_ notices: \[InboxNotice\]\?\)/,/^    \}/')
if ! print -r -- "$heard" | grep -q 'InboxNotices.unseen(notices)' || ! print -r -- "$heard" | grep -q 'SocialSample.unread'; then
  print -r -- "FAIL signed in, the Library tab's Inbox count is the server's unseen rows (heard: InboxNotices.unseen); only signed out does it show the samples' count"
  fail=1
fi
opened=$(print -r -- "$state" | awk '/    func set\(_ shown: Bool/,/^    \}/')
if ! print -r -- "$opened" | grep -q 'markSeen()' || ! print -r -- "$state" | grep -q 'CreateService.shared.inboxSeen('; then
  print -r -- "FAIL the server's rows are marked seen when Inbox opens (set(true) calls markSeen, which sends inboxSeen), not when they load"
  fail=1
fi
refresh=$(print -r -- "$state" | awk '/    func refresh\(\) async/,/^    \}/')
if ! print -r -- "$refresh" | grep -q 'CreateService.shared.inboxNotices()' || ! print -r -- "$refresh" | grep -q 'heard('; then
  print -r -- "FAIL the count is read from the server without opening Social (SocialInboxState.refresh reads inboxNotices)"
  fail=1
fi
unread=$(awk '/^final class HomeUnread/,/^}/' $app/Views/Library/LibraryView.swift)
if ! print -r -- "$unread" | grep -q 'SocialInboxState.shared.refresh()' || ! print -r -- "$unread" | grep -q 'socialUserID'; then
  print -r -- "FAIL the tab's count is read again at launch and whenever the signed-in account changes (HomeUnread refreshes on socialUserID)"
  fail=1
fi
load=$(awk '/    private func load\(\) async \{/,/^    \}/' $app/Views/Social/InboxNoticeRows.swift)
if print -r -- "$load" | grep -q 'inboxSeen' || ! print -r -- "$load" | grep -q 'SocialInboxState.shared.heard(notices)'; then
  print -r -- "FAIL Inbox's rows hand what they read to the count (heard) and do not mark it seen on load, so Social building its Inbox page never clears the count unseen"
  fail=1
fi
exit $fail
