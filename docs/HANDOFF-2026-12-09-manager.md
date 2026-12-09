# Handoff: manager chat (Dec 8-9)

## Done
- All 8 session branches combined into main (0079e37e), rename script run once; sharing work added on top (main c0229649).
- Sessions: Library bugs, Backroom rename, Song comments, Social links/QR, Personality, Everyone-rated (clean songs), UI library, Weekly usage. All work from main now.
- Workflow: sessions cannot push to main. They commit on their own branch on top of origin/main, push it, and send the commit to the manager, who fast-forwards main.
- Every session sends the manager a 2-4 line update after every turn, ending in NEXT / NEED.
- Owner picks made by the manager on the owner's word: Send A, profile code B, song comments design final (count by star, volume+buttons hide, taller waveform, two-line bubble, popular comments first).

## Open
- Nothing on main has been compiled for iOS. GitHub Actions is blocked by billing and the owner can't fix billing (Dec 9). The IPA workflow runs on main only by hand (Actions > IPA > Run workflow).
- Supabase connector not signed in: everyone-rated's clean_maps migration (OK'd) waits on it.
- Owner phone checks wait on a build (see TODO.md).

## Next
- Find a build path that needs no GitHub billing (see the owner's answer in the new chat), then one build of main, fix compile errors through the sessions, and send the owner one check list.

## Owner preferences
- Very short messages, one status table, recommendations instead of questions, decide for the owner when told to. Tell the owner as soon as something needs them.
