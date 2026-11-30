# Handoff: social-bugs (Nov 30 14:00)

## Goal
Social chat. Read docs/social-decisions.md first. Relay is ab-3b (ListAgents); report there after each commit, never install. Owner picked A: a search button in the Social top bar for finding friends, wired to the live backend. Then relay asked: real profiles + live listening (done), a still for name/username rows (done, waiting owner OK, do NOT build), then three owner phone bugs + one gate failure (open, below).

## Owner's last 10 messages (word for word)
> You are the Social chat. Read docs/social-decisions.md first, then docs/briefs/social-continue.md. Backend piece 1 is committed (870cc2d2). Next: a search button in the Social top bar for finding friends (owner picked A), wired to the new profiles and friend requests. Anything needing the paid Apple account waits. Commit named files often (the Mac restarts often), never install. Report to the relay chat (ListAgents, the ab-* session) after each commit.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 54862263 Find Friends: search button left of your picture, live search of profiles by name/username, Add / Requested (cancel) / Accept, lists requests and friends; needs Create sign-in. Checked: whole-app compile, scripts/tests/social-friends.test.sh (in gate.sh).
- 2a31b38a Real profiles from Find Friends (SocialLiveProfile, SocialLiveFriendButton); Settings profile song / favorite four PATCH to backend; live listening (SocialListening in SocialProfile.swift, started from BackroomApp under DEBUG; ghost synced to social_settings, ghost on deletes listening_now row); notes row shows friends' listening when signed in. Checked: test passes; my files compiled (only error was another chat's ContentView.swift).
- Still for name + username rows added at TOP of https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z (version 7). Relay to send owner a one-line description; not sent yet: 'Two rows, Name and Username, at the top of Settings › Social so friends can find you; tap Username to pick one, a check shows when it's free.'
- Live backend has 2 profiles, both with no name/handle, so search finds nobody until rows ship.

## Next
1. Gate failure (blocks other chats): SocialChatPage.swift swipe-to-show-times drag (timesDrag, ~lines 74-84) must use the shared PageSwipeDrag (see scripts/page-swipe-one-path.sh). Fix, commit.
2. Black strips behind Social's top bar and tab bar (owner, phone): likely cause SocialView's GeometryReader + .clipped() cut the scroll content to the safe area so nothing shows under the bars. Try .ignoresSafeArea(edges: .vertical) on the GeometryReader (keep clipped), check scroll views still inset their content. Report cause in plain words.
3. Social <-> Inbox: owner can get to Inbox but can't swipe back to Social. SocialEdgePull (SocialView.swift) on the Inbox needs an overscroll >70 at the bottom of the Inbox list. Cause not found yet; suspect bottom insets/tab bar area or the fix in 2. Both directions must work, bell still toggles.
4. Profile <-> chat loop: chat header opensProfile (sheet) -> Message pushes chat -> header opens another profile sheet, forever. Plan: SocialChatPage(person:, fromProfile:) and SocialProfileSheet/SocialProfilePage(fromChat:) passed explicitly (env does not reach pushed pages reliably); chat header with fromProfile -> dismiss(); profile Message with fromChat -> dismiss(). Applies to SocialLiveFriendButton too.
4b. Notes row at the top of Social is cut off (owner, phone): it must scroll sideways with no scroll bar, nothing clipped (covers, the floating profile pictures hanging below the cover, song and artist text). See SocialNotesRow in SocialView.swift (ScrollView(.horizontal), GridTile, hang 10); likely needs scrollClipDisabled or vertical padding inside the scroll view; may be the same safe-area clipping as item 2.
5. After each: commit named files only (many other chats' edits are in the tree), report cause to ab-3b. Then propose 2-3 next Social tasks to ab-3b.

## Owner checks waiting
None given by this chat; nothing installed from it.

## Dead ends
- Simulator is banned by hook; phone install is not this chat's job. Reason from code.
- app-typecheck shares one build lock with other chats; 'database is locked' means another chat's build, just rerun.
- pbxproj is regenerated by xcodegen in app-typecheck; stage only your own hunks (git apply --cached) since other chats have edits there and in gate.sh.
- Bash timeout max 60s; run typecheck in background.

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
    ?? docs/HANDOFF-2026-11-30-social-bugs.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/album-look.md
    ?? docs/briefs/artist-photos.md
    ?? docs/briefs/button.md
    ?? docs/briefs/cache.md
    ?? docs/briefs/lyrics-tap.md
    ?? docs/briefs/organize-folders.md
Not pushed:
    0cced593 Lyrics that could not load (no internet, timeout, a site down) are tried again next time and say "Couldn't load lyrics"; "No lyrics" is kept for 30 minutes only when every site answered with nothing
    65bf155c The tab-switch log line sits in its own small piece, so the tab screen compiles reliably again
    ded1d1fd Never save web-proxy recordings, keys or certificates in the project
    2a31b38a Social (Debug builds): real people's profiles open from Find Friends with their name, username, profile song and Favorites, and Add Friend / Requested / Accept / Message; your profile song and favorite four go to the backend when changed; your current song is shared with friends (never in ghost mode, and turning ghost on removes it); when signed in, the notes row shows friends' real songs
    acc94978 To-do list: old saved web traffic still on GitHub
    538bb02c To-do list: put back the tab crash item
    70d7b441 Delete the saved web-traffic files and stop saving tool cache files in the project
    c85f2555 To-do list: tab crash item and what is needed to find it
    4e937525 Test builds save any crash (reason and steps) to amr-crash.txt in the app's Files folder, and the touch log records tab switches, Library page changes and the music bar shrinking or growing
    46ede051 Unfinished test for replacing a dead stream link; the app code is not written yet, so it fails
    7c2b908b Handoff: speed and cache chat, lyrics retry ready to commit and dead stream link test written
    5d3fdafa To-do list: add the folder tidy-up, waiting to move
    34f62f2d Handoff notes for the Folders chat: plan saved, waiting for the move
    6c33b12b Folder plan: where each app file will go (nothing moved yet)
    54862263 Social (Debug builds): a search button left of your picture in the Social top bar opens Find Friends: search real people by name on the live backend, Add, Requested (tap to cancel) and Accept, with your friend requests, friends and sent requests listed; asks you to sign in on Create first
    870cc2d2 Social backend piece 1 on the live database: profiles with name, profile song and favorite four; friend requests that need accepting; Social settings, live listening, plays, blocks; rules test with throwaway users
    976af4d8 Handoff notes for the Album Look chat: song-row 3-dots tinted, what to check
    9d8d9c78 Album page song-row 3-dot buttons take on the album color like the other see-through parts: the dots are drawn outside the menu and the menu sits over them; the gate stops album page menus that draw their own glyph
    7d987e1c The app skips lyrics the add-on marked as another song when picking synced lyrics by itself, and keeps that mark on saved sheets
    b5eca232 Social profile and Favorite four pages use the shared gap between list boxes
