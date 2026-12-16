# Handoff: Backroom scrobbling (Dec 16, branch claude/r6-scrobble)

## Done
- Server (commit 3ad85a0): Supabase Edge Function `supabase/functions/scrobble`, a copy of Last.fm's Audioscrobbler 2.0 API under Backroom's name, at `<SUPABASE_URL>/functions/v1/scrobble/2.0/`.
  - Methods: auth.getToken, auth.getSession, auth.getMobileSession, track.scrobble (up to 50), track.updateNowPlaying, track.love, track.unlove, user.getInfo, user.getRecentTracks, user.getTopArtists, user.getTopTracks, user.getTopAlbums.
  - Same as Last.fm: api_sig signing, error codes, and answers in XML or JSON.
  - Extra routes, each a POST with the user's Backroom JWT: `/api/keys` (developer key), `/api/approve` (web sign-in token), `/api/app-session` (the app's own key and session), `/api/privacy` (make the profile public).
  - Migration `20261216120000_backroom_scrobbling.sql`: a server-only `scrobble` schema. Session keys are stored only as hashes, 2,800 scrobbles a day at most, profiles private until made public.
  - Tests: `supabase/tests/scrobbling.sql` (local Postgres) and `supabase/functions/scrobble/*.test.ts` (Deno, against Last.fm's documented examples).
- App (commit 3bbbad4): scrobbles go to Backroom and to Last.fm through one shared path (`Scrobblers`; Core `ScrobbleDestination.swift` with 6 tests and 5 mutation rows). Not compiled for iOS.
- Portable gate: 438 steps, 1 failed. The failure, `list-box-gap`, also fails on the base commit 7d50327.

## Decided since (owner, through the manager, Dec 16)
- Scrobbling moves into a module (backroom-app/scrobble), built by the modules chat (session_017c3W6pi7ajkf2v5whviZLU).
- The app half (3bbbad4) will not be merged as it is; the modules chat reuses its ideas. It has the server contract and notes.
- The server half stays as it is until the owner OKs going live.

## Next
- With the owner's OK: apply migration 20261216120000 (after 20261215220100), then deploy `scrobble` without JWT checking (`supabase/config.toml` sets verify_jwt = false; the MCP deploy tool needs it passed by hand).
- Not built:
  - the web sign-in page (joinbackroom.app/scrobble/auth) and the app link it should open to approve the token;
  - a developer page on the website;
  - a rate limit per key;
  - a short custom domain for the API.
- Owner to confirm: whether scrobbling to Backroom is on by default, and a privacy policy line saying plays go to Backroom's server.
