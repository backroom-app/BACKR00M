# Handoff: phone-checks-dec1 (Dec 01 13:15)

## Goal
Owner: "i need to know what i need to check yesterday we did alot of unmonitored work" — go through Nov 30's work that is on the main branch (create-backend), have the owner check it on the phone, and fix what fails. Side branches (speed-perf 22, lyric-meanings 9, account-check 6, social-fix 4, cleanup 4 commits from Nov 30) are NOT merged and NOT on the phone; owner: "not yet but i need to test these on main" — merge later, one at a time, riskiest (account) last, only when the owner says.

## Owner's last 10 messages (word for word)
> then say that??/

> fx rest of list

> 2. what download mark this makes no sense u still havent fixed it

> bully (not deluxe) no check bully deluxe check

> ok what next

> its there but its opacity is too low it doesnt match other items

> when scrolling down in library glass behind edit button remains

> the bug is obvious
> 
> [skill router: the pstack-principle-never-block-on-the-human skill likely applies; read ~/.claude/skills/pstack-principle-never-block-on-the-human/SKILL.md with the Read tool and follow it if it does (it is hidden from the skill list, so do not use the Skill tool), and start your reply with "(never-block-on-the-human)" so the user sees which one.]

> every other thing does it righ

> toolbar items alsod ont cleanly move when switching swipe tabs. make the icons crossfade and glass resize/divide into smaller glass/merge into bigger. simple change.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- afcf1734: multi-disc album background (blur switches to each later disc's cover from its Disc header down, 120pt blend). Compiles; NOT seen by owner yet.
- Owner confirmed on the 12:29pm build (2bf02c86): playback + history intact, own lyrics files load, lyrics follow fast song switches, music bar crash fixed, Library page swipe freeze fixed, album see-through colors, bottom-right bell/star. TODO marked, pushed.
- f63d2791: album description text now Palette.rowDots (same gray as artist/genre line; was trackNumber, owner: "opacity too low"). Not installed.
- 4e591005: Library Edit glass hides with the button on scroll (LibraryView.body doesn't observe LibraryChromeState on purpose, so the glass visibility moved into LibraryTrailingToolbar, a ToolbarContent that observes it); top-right buttons crossfade and glass splits/merges on Library/Social/Settings swipe (toolbarPage set inside withAnimation in onChange(of: libraryPage)); top-bar profile pictures get .topBarPictureGlass() (clear interactive glass) in Social top bar and Inbox reaction page. Typecheck ok. Not installed, not gated yet.

## Next
1. Install the batch (f63d2791, 4e591005) once the phone is on USB — ask first; sign-install's Xcode tunnel failed today, so if it fails use the pymobiledevice3 route in Dead ends. Then ask owner to check: description gray, Edit glass on scroll, top-right crossfade/glass split on page swipes, profile picture glass press.
2. NEW owner bug (unstarted): "when i swipe from social to inbox i cant swipe back down" — Inbox opens by swiping up from Social; swiping down doesn't close it. Commit e6536dc1 (Nov 30) added "swipe up past the bottom of Inbox goes back to Social"; check that path. Test first if it's logic. Owner's target (word for word): "i want swiping up and down between social and inbox to feel just like swipoing vertically between library and social" — use the same shared swipe as the Library/Social page swipe (PageSwipeDrag / SwipePager), following the finger both ways. Owner then added "except vertical": the same feel as the sideways Library↔Social page swipe, turned to go up and down.
3. NEW owner bug (unstarted): "the x button in album of the week isnt a custom toolbar" — the recap reveal (Social weekly recap, 37581ff3, SocialRecap*) close X is hand-made; it must be the shared top-bar button (TopBarButton / system toolbar close), per the top-bar-one-button rule.
3b. NEW owner request (unstarted): "when u click the profile picture it should open a half sheet not a full sheet" — the Social top-bar picture (SocialMeButton → SocialProfileSheet) opens full screen; make it open at half height through the shared `.sheetHeights(...)` (CLAUDE.md rule). Owner then: "same for search" — the Social top-bar search button (SocialFindButton → SocialFindFriends) opens at half height too.
4. Bully regular shows no download checkmark though its songs are saved; Bully deluxe shows it (owner, Dec 1). Sonnet helper found NO proven cause (phone dropped off USB). Leads: the fallback-match map (amr.offlineFallbackMatch.v2) is never read by AlbumDownloads.status, only by PlaybackCoordinator ~538-554; OnlineAlbumView.refreshInLibrary (~line 80) looks up library tracks by raw path while ids are "local."+path. Needs phone data: pull settings.json (amr.offlineRemap.v1, amr.offlineFallbackMatch.v2) + library DB, or touch-log lines "album download started=" from the regular Bully page. Then failing test, then fix.
5. Owner checks still open (list below), items 1 and 4-13.
6. Optional, owner offered: make sign-install fall back to the pymobiledevice3 cable install when the Xcode tunnel fails (owner hasn't answered).

## Owner checks waiting
Build on phone: 12:29pm Dec 1 (2bf02c86), confirmed via `pymobiledevice3 apps query com.thirdparty.musicreplica` (AMRCommit). It lacks f63d2791 and 4e591005.
1. Album page, an album where each disc has a different cover: blurred background shows Disc 1's cover at the top; from the Disc 2 header down it blends into Disc 2's cover, edge moves with the header.
2. Album page download button — FAILED: Bully regular no check (Next #4).
3. Description after leaving early: present, but gray too dim — fixed in f63d2791.
4. Top bars no background, glass circle buttons — owner found Library Edit glass stays on scroll (fixed 4e591005) and asked for crossfade/glass morph on page swipes (4e591005).
5. Social → picture → Settings slides in from the right.
6. Social notes row scrolls sideways before page turns.
7. Social → profile → Message → tap name goes back, no pile-up.
8. Social chat swipe-left shows message times following the finger.
9. Inbox reaction page uses the normal top bar.
10. Streamed song whose link dies resumes from the same spot.
11. Search: empty/failed search works on retry.
12. Artist page keeps bio/birth date/hometown after reopening.
13. App opens and plays after the Nov 30 folder move.
Owner wants each check worded as: where in the app → what you'll see (not code names). They were annoyed by vague items ("then say that??").

## Dead ends
- First "what to check" list was built from `git log --all`, which mixed in side-branch commits not on the phone; owner caught it. Use `git log create-backend` only.
- `xcrun devicectl` tunnel to the phone failed all day ("tunnel connection failed", RemotePairingError 4), even after killing CoreDeviceService/remotepairingd. Install that worked: zip DerivedData/amr-build/.../AppleMusicReplica.app into Payload/ → `pymobiledevice3 apps install amr.ipa` (doesn't launch the app; owner opens it). Then write the commit to ~/.amr-last-install.
- Helper cap is 4 at once (hook); helper model/effort must be set explicitly (haiku medium / sonnet high).

## Repo state
Uncommitted:
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/d0a34308adf4dc5a541090ac912c527098671da4384b72f425c01606370bbc84.txt
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-12-01-phone-checks-dec1.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/album-look.md
    ?? docs/briefs/artist-photos.md
    ?? docs/briefs/button.md
    ?? docs/briefs/cache.md
    ?? docs/briefs/lyrics-tap.md
    ?? docs/briefs/organize-folders.md
Not pushed:
    4e591005 Library top bar: Edit glass hides with the button on scroll; the top-right buttons crossfade and their glass splits or merges when swiping between Library, Social and Settings; top-bar profile pictures press like glass
    f63d2791 Album page description under Play/Shuffle uses the same see-through gray as the artist name and genre line
