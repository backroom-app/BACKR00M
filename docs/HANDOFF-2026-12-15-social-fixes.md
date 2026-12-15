# Handoff: social fix round (Dec 15, branch claude/fix-social)

Writer: social (one of 7 writers; manager session_017c3W6sNFaCHC3JTbrvgDv9 merges all into claude/build-dec14).
Plan and spec: origin/claude/wizardly-allen-z1pay2:docs/owner-requests/PLAN.md and STATUS.md (section 4, bug list #8-12, #35, #36).

## Done (pushed, written on Linux; the IPA job compiles them)
- #8 Inbox arrow is the first row of Social's list (SocialView.swift; inbox-arrow.test.sh).
- #9 Profile pictures take Apple system colors (Core/Models/ProfileColor.swift; ProfileColorTests, profile-colors.test.sh).
- #12 Report: reasons menu on notes and profile •••, one report per thing, saved in Social Reports.json, reported person hidden (Core/Models/SocialReport.swift, Views/Social/SocialReportStore.swift; social-report.test.sh). No server yet.
- #35 Friend requests / Messages from are menus (SocialSettings.swift; social-settings-menus.test.sh).
- #36 School search with Apple Maps school places (Core/Models/SchoolSearch.swift, Views/Social/SocialSchoolSearch.swift); school pages use the picked name.
- Section 4: grouped Inbox (InboxGroups), picture zoom into profiles, Settings search, Spotify fields hidden until set up, Play Clean Versions switch, private listening by default (ListeningShare), song card left of its message, send idempotency key (SentKeys), locked/lifted recap card.

## Done by others with my OK (land at merge)
- #10/#11 Inbox stays open: library removed `SocialInboxState.shared.close()` (791e164e, claude/fix-library).
- session-places privacy grep lets MKLocalSearchCompleter through (stats, bbcec92a3).
- Sent-song card sizes 36/24/200 (chrome, 9f3f7064); CreateView(inSheet: true) and recap push `.onReceive` in SocialInbox (chrome); PastRecap from real week in openRecap (stats); Choose Export File gated (library).

## Not done
- Debug crash (needs phone log), pixelated school names (needs screen picture), two-phone share, comment/messages backend (backend writer, owner OK).

## Next
- Check the IPA run for ef5767a7 (gh api repos/backroom-app/BACKR00M/actions/runs?branch=claude/fix-social); fix compile errors; then send "DONE social" to the manager.
- Local gate: only session-places (fixed on stats' branch) and ci-last-green (fails on the base too, environment) were red.
