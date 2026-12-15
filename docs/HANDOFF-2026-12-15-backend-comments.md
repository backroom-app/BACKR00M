# Handoff: backend writer, Dec 15 (branch claude/fix-backend)

Fix round from docs/owner-requests/PLAN.md (branch claude/wizardly-allen-z1pay2). Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (written and tested locally, nothing applied or deployed)
- Song comments backend: migration 20261215120000_song_comments.sql, rule test supabase/tests/song_comments.sql (15 checks).
- Comments client: Backroom/Core/Comments/CommentWire.swift (+ CommentWireTests, 4 mutation rows), Backroom/Backend/Comments/CommentsService.swift, Now Playing SongComments*.swift read and write the server (Debug falls back to samples while the migration is not live).
- Duplicates: DuplicateLibrary.sweep(); the call in LibraryScanner is left for the manager's merge (after ArtworkStore.removeUnreferencedArtwork(): `if !commitUpserts.isEmpty { await DuplicateLibrary.shared.sweep() }`).
- Inbox rows and recap push (stats items 98, 100): migration 20261215130000_inbox_rows_and_push.sql, supabase/tests/inbox_push.sql, Edge Function send-push (+ handler.test.ts), weekly-recap Worker calls it.
- Comment count button hugs its content (nowplaying request, owner #27).
- Clean maps client already existed (CleanPipeline); nothing to change.

## Confirmed by owner
Nothing yet: the migrations, deploys and APNs secrets need the owner's OK (see TODO.md "Song comments backend").

## Next
- The branch does not compile for iOS until chrome adds to CreateService.swift:
  `extension CreateService { func rpc(_ name: String, body: [String: Any], signedIn: Bool = true) async throws -> Data { try await call("rest/v1/rpc/\(name)", body: body, auth: signedIn) } }`
  (asked session_017c3W6t3FbM55Nu14p9mTva). Then read the IPA run for claude/fix-backend and fix any compile errors.
- Send "DONE backend" to the manager once CI compiles.
- App push registration (chrome, Backend/Support): register_push_device / remove_push_device, open the recap on a `kind: recap` push.
- Not built: Jev review of moderation_events, grouped reply/like notifications, match picker, timeline offsets, ads, song identification.
- Local setup used: Swift 6.2.4 in /opt/swift, swiftlint with LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib, deno 2.9.9; the clone was unshallowed so the push hook can find a merge base.

## After the merge (Dec 15, later)
- The merged build d88e51bf3 failed on SongComments.swift:141 (`PlaybackCoordinator.shared`). Fixed in 8c26bc2d2 on claude/fix-backend (`MusicBackend.shared.player.currentTrack`); the manager cherry-picks it onto claude/build-dec14.
- A branch rebased on claude/build-dec14 cannot be pushed from here: the push hook refuses another writer's commit bc47373c8 (mutations.tsv, no Test-edit). Put fixes on top of origin/claude/fix-backend instead.
- "DONE backend" was sent to the manager with the per-item list.
