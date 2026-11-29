# Handoff: artist-photos (Nov 29 02:31)

## Goal
You are the Artist Photos chat; only task is docs/briefs/artist-photos.md (read it): artist pictures on Library, Stats etc. must be the real Apple artist photo, album art only as fallback, one shared piece, test red first, commit, never install (applemusicreplica-37 installs). Send status and questions to ab-17 with SendMessage, short and plain, not to the owner.

## Owner's last 10 messages (word for word)
> Read docs/briefs/artist-photos.md first, then do the task it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
Nothing committed yet (only this handoff). Written, uncommitted:
- Test scripts/tests/artist-photo.test.sh + scripts/tests/artist-photo/main.swift; red proof .tdd/red/0f981ac006a019d455319496b6eb53d00c58b13253fced6b9d05baf57514be9b.txt (commit it; the other untracked .tdd/red files are not mine); green after the fix.
- New: Backend/Search/ArtistPhotoRules.swift, Backend/Search/ArtistPhotos.swift (name -> ArtistPageLink id -> Apple catalog `artists/{id}` artwork, else artist page header circleArtwork; shared Store "ArtistPhotos"), Views/ArtistPhotoView.swift (name, size, known: Apple photo already in hand, fallback: album art).
- Edited, all hunks mine: ArtworkCache.swift + ArtworkView.swift (keepsOnDisk), AppleSearchSuggestions.swift (artistPhotoTemplate), AlbumArtistsPopover.swift, AppleSeeAllViews.swift, OnlineArtistView.swift, SearchView.swift (circles use ArtistPhotoView). Every other modified file belongs to other chats.
- NOT verified: whole-app compile (scripts/app-typecheck.sh was started, no result seen), nothing tried on a phone, live Apple catalog answer not checked (public artist page for Taylor Swift does carry a real photo; fixture has circleArtwork).

## Next

1. Run scripts/app-typecheck.sh (it regenerates project.pbxproj). Check with git log whether another chat already committed any of my files.
2. Commit only my files (run /verify first, per Bash rule). project.pbxproj is shared and holds others' lines: stage only the 3 new files' entries. Commit trailer `Closes-bug: artist pictures use album art`.
3. Message the Pinned Library chat (applemusicreplica-87, or its successor: check ListAgents). It holds LibraryListsView.swift, RadioView.swift, StatsLook.swift, LibraryHome.swift and will say when its batch is committed (see its handoff, commit a35ead94). My last message to it was blocked and never sent: tell it the view exists and I do the swap after its commit.
4. After that: round case of ArtworkGridTile (StatsLook.swift) -> ArtistPhotoView(name: title, size: side, fallback: url); Stats list rows in RadioView -> ArtistPhotoView(..., size: 56, fallback: artist.artworkURL); delete ArtistAvatar and any other artist album-art lookup (LibraryListsView, LibraryHome).
5. Replace scripts/artist-avatar-one-path.sh (fails already on HEAD: two lookups; my view adds a third) with a guard allowing artist art only through ArtistPhotoView (also ban circular ArtworkView for artists), wire into gate.sh with `|| exit 1`, add scripts/tests/artist-photo.test.sh to gate.sh, add a CLAUDE.md rules-table row.
6. Tell ab-17: ready to install; also that scripts/one-work.sh fails on MusicFolderWatch.swift (OperationQueue, committed before this chat, not mine).

## Owner checks waiting
None given yet.

## Dead ends
None. iTunes search has no artist pictures, so the photo comes from the catalog / artist page. HomeExploreView tracker artist images are a separate source, left alone.

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Artwork/ArtworkCache.swift
     M AppleMusicReplica/Backend/Local/LibraryPinList.swift
     M AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift
     M AppleMusicReplica/Views/AlbumArtistsPopover.swift
     M AppleMusicReplica/Views/AppleSeeAllViews.swift
     M AppleMusicReplica/Views/ArtworkView.swift
     M AppleMusicReplica/Views/LibraryHome.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/OnlineArtistView.swift
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M AppleMusicReplica/Views/StatsLook.swift
     M scripts/tests/library-pins/main.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
Not pushed:
    5dde32b0 Songs and album folders added, moved or removed in the music folder show up in the Library by themselves while the app is open
    9852baee The blue Favorites circle on Library turns into the Import audio pill while swiping to Settings, and back
    ec5f7609 TODO: Social picks and the built Listening Now and Inbox screens
    4ce46fee Social (Debug builds) shows sample screens: Listening Now has friend cards with Play / Up Next or Preview / Album and a comment thread (100 characters) on the first card; Inbox has a sent song with a quote, 4 emoji reactions, comments, Message opening a one-to-one chat, and Earlier rows
    aec70f88 Debug builds get a Social page between Library and Settings, with a Listening Now / Inbox switch
    2523c8a0 Downloading the regular or deluxe of an album picks that version's own upload, never reuses the other version's file without the sound check, and notes single-upload songs in the touch log
    2033d067 Library page is fixed sections: Pinned, Playlists, Recently Added, Artists and Songs in sideways pages, each with See All; the pencil turns into a checkmark and lets you drag albums, playlists and artists into Pinned; album, playlist and artist menus have Pin and Unpin; a blue Favorites circle sits bottom right; the album sort lives in Albums See All; Regenerate Database is now Reload Library; artist Top Songs and Library Songs share one sideways song pager
    b93ca800 A song swiped right to keep stays kept after the app is closed and installed again, and the launch sheet and Queue count skip songs with nothing left to remove
    ac3ee7e1 Handoff: per-version download audio fix, written and tested, not yet committed
