# Handoff 2026-11-28 (late night): Bully split, ChatGPT review, dots still

Follows docs/HANDOFF-2026-11-28-dots-social-chatgpt.md. The owner talks through the chat "ab-17": message it on every install with what's in it, and answer its questions there. You are the main builder: only one compile at a time on the Mac (check `pgrep -fl xcodebuild` once; never loop). Other chats ask you to include their commits in your installs.

## Done
- Installed the Search chat's fixes (build 11:17pm), then the Bully fix (build 11:29pm). Told ab-17 both times.
- Bully bug: music videos and guest songs had album artist "Kanye West & Guest", so Library split Bully into 5 albums. The page showed one piece (the videos), the download circle followed only that piece, and the 5 tiles all opened Bully. Fix: `CatalogMerge.guestCreditBase` (Backend/Search/CatalogIdentity.swift), used by `MediaLibrary.mergingGuestCredits`; test in scripts/tests/catalog-identity/main.swift (proven red first). Commit fc01b3e7 also swept in another chat's AlbumEditions code (compiles, test passes).
- ChatGPT social review: the first answer had stopped halfway. I asked it to write the whole answer again and sent the full reply word for word to ab-17.
- Page dots still sent to the owner and ab-17: scratchpad image of a dots pill on the left and a narrower Import audio on the same line, just above the music bar.

## Next
0. FIRST: tell ab-17 that build 11:29pm is on the phone (Bully fix; I couldn't send it before handing off). Check list: Library shows Bully deluxe once; opening it shows every song and the download circle moves; on Ye's artist page each album opens its own page. Also reply to applemusicreplica-34 that dfd3241d is in or will be in the next install.
1. Wait for the owner's phone check of build 11:29pm (Bully shows once, all songs show, download circle moves, artist-page albums open their own page). If the circle still doesn't move, pull Documents/amr-touch.log (see docs/HANDOFF-2026-11-28-search-close-3.md for the copy command).
2. Include dfd3241d (and c852f1d6, Library regular+deluxe as one tile, from the album-versions chat) in the next install. They may already be in build 11:29pm (it built the working tree around 23:27); check the commit times. Owner checks from applemusicreplica-34: search BULLY and eternal sunshine, open Ye's artist page; the regular version shows and can be downloaded.
3. Dots beside Import audio: build only after the owner OKs the still. Code: PageDotsPlacement.swift (scripts/tests/page-dots.test.sh), StatsPageDots in Views/RadioView.swift, FloatingUniversalButton + FloatingButtonFrame in Views/UniversalButton.swift, BarFollow.swift, MiniBarFrame in Views/Tips.swift.
4. Owner to OK the social draft now that ChatGPT's review is in (TODO "Social").
