# Handoff: Round 3 comments writer, Dec 15 (branch claude/r3-comments)

Manager: session_017c3W6sNFaCHC3JTbrvgDv9. Items: TODO.md "Next round: comments".

## Done (Linux; views not compiled for iOS)
- Server: migrations 20261215180000 (song_recordings, comment_song) and 20261215180100 (grouped comment notices: one notifications row per comment and kind, read by comment_notices, marked by comment_notices_seen). Rule test supabase/tests/comment_notices.sql. Not applied live (owner's OK needed, after 20261215140000).
- Core: CommentVersionShelf and CommentWave (CommentVersions.swift), CommentMatch and CommentMatchMemory (CommentMatch.swift), CommentNotice and CommentNoticeText (CommentNotice.swift), with CommentVersionsTests, CommentMatchTests, CommentNoticeTests and 7 mutation rows (all killed).
- App: version swipe in SongCommentsPane (SongCommentVersionSwipe.state, a PageSwipeState) with waveform pages in PlaybackBarRow; SongCommentMatchPicker; CommentNoticeRows in Social Inbox; CommentsService match/link/refuseMatches/song(madeBy:)/recordings/notices/seen.

## Next
- Read the IPA run for claude/r3-comments and fix any compile errors in SongComments.swift, SongCommentsViews.swift, NowPlayingProgressBars.swift, CommentNoticeRows.swift.
- Phone checks: docs/maintainability-map/mac-owed.md ("Comments next round").
- Not built: APNs pushes for comment notices (send-push sends only the recap).
