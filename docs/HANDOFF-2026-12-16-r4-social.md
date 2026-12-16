# Handoff: Round 4 social, chats and account (Dec 15-16)

Writer: Round 4 social (manager session_017c3W6sNFaCHC3JTbrvgDv9). Branches: claude/r4-social (merged), claude/r4-chat (merged), claude/r4-account (this one).

## Done
- Profile link opened over a sheet closes the sheet first (`PresentedSheets.close`); missing song link uses the toast. `link-over-sheet.test.sh`.
- Social reports reach the server: migration 20261215210100 `report_person` (live since Dec 15), app sends and retries (`SocialReports.call`, `SocialReportStore.send`). `SocialReportTests`, `social-report.test.sh`, `supabase/tests/social_reports.sql`.
- Inbox reads server reactions and friend request/accept rows, marks seen (`InboxNotices`, `InboxNoticeRows`). `InboxNoticesTests`, `inbox-live.test.sh`.
- Real chats and song sends (`ChatThreads`, `ChatSend`, `SocialChats`, `CreateService.chatRows/send`); migration 20261215210200 (song-only rows, `song_id`, `client_key`), not applied. `ChatThreadsTests`, `social-chat-live.test.sh`, `supabase/tests/social_chat.sql`.
- Account sheet and Create tab share one action list (`CreateAction`); CreateView tinted white. `create-actions-one-list.test.sh`.
- Create links blue through one shared `linkStyle()` (Theme.swift: `Palette.link` + `.seeThrough`). `create-see-through-text.test.sh`.
- IBM Plex Mono: watermark only (already in place).

## Confirmed by owner
- Real chats and song sends: yes (Dec 15). Plex Mono: watermark only (Dec 15). Links on Create stay blue with the see-through blend (Dec 16).

## Next
- Owner OK to apply migration 20261215210200; until then a song sent with no words fails with a toast.
- Not built: live chat updates while a chat is open, message push, unread counts, Inbox badge from live rows, server recap row in Inbox.
- Phone checks for all of the above are in docs/maintainability-map/mac-owed.md.

## Dec 16 follow-ups (claude/r4-account)
- Done: account sheet and Create tab share `CreateAction` (abb781b3); Create links blue through `linkStyle()` (3ed331ae); profiles open from Messages and Inbox friend rows with the album zoom out of the row's picture (211372525, `profile-zoom-from-messages.test.sh`).
- Not started (owner, Dec 16, screenshot of Ava Kim's chat on Debug IPA 65e340d0): "In messages the bottom message sits too high from music bar." What reading the code shows: `SocialChatPage` docks `MessageBar` with `.floatingRowBelowContent`, which is `.barAccessory(room: .content)` (Views/Shared/BarAccessory.swift: one lane gap above the measured music bar from `BottomStack.insets`, or `BottomStack.unplaced` while no lane is measured); `MessageBar` adds no vertical padding; the list adds `.padding(.vertical, Design.Space.l)` below the last bubble on top of the reserved room. Next: compare the screenshot's gap with the lane gap and `Design.Shared.barAccessoryUnplacedRoom` (an unmeasured lane on a pushed page would explain a bigger gap), then fix it there for every bar-docked row rather than with a padding in the chat; the composer must still rise with the keyboard. Test first (a scripts/tests check on the chat's bottom room), red proof, Closes-bug.
