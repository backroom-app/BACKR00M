# Handoff: Supabase sync (Dec 15, 2026)

Branch `claude/supabase-sync` (from `claude/build-dec14`), local only. The owner declined pushing from this chat; the manager chat (Backroom pending work catch-up) received every commit as a patch and pushes.

## Done (confirmed by checks, not yet by the owner)

- 0dc720a: the 11 live-only migrations in the repo, byte for byte (md5 checked against live). New migration `20261215140000_live_only_followups` (6 foreign-key indexes, RLS on 2 autoplay tables). Local stub keeps pgcrypto in `extensions` like live. Rule-test edits in create_tab, social_messages and no_data_exposure. All 24 rule tests pass locally.
- 399d530 + e30fd18: Favorites and playlists open one `SongListPage` (Share and ••• in the top bar, Track Info and Add to Playlist on rows, the tile's grid cover, no row stars on Favorites). `SongCover.mosaic` picks one cover per album. Guard `scripts/tests/song-list-page.test.sh` proven red, then green. The Swift test `mosaicShowsEachAlbumOnce` was not run (no Swift toolchain here).
- 1c549a5: `docs/SUPABASE-LIVE-STATE.md`. All 44 pending migrations apply on live in one rolled-back transaction; live has 3 users and no other rows.

## Next

- Owner decisions listed in `docs/SUPABASE-LIVE-STATE.md` ("Needs the owner's decision"): two comment systems, old comments readable by any signed-in user, the comment Pro pass, and the OK to apply all 44 migrations in order.
- After the OK: apply in the doc's order, set the secrets, deploy the functions and the weekly-recap Worker (renamed).
- Module reorder (owner bug) belongs to the playback writer. Its cause: `ModulesView.installedInOrder` rebuilds the list role by role, so a drag across roles snaps back.
- Not done: comparing live Edge Function code with the repo, and listing which secrets are set live.
