# Fix round: nowplaying writer (Dec 15)

Branch `claude/fix-nowplaying` from `claude/build-dec14` (dc5c742e). Plan: `docs/owner-requests/PLAN.md` on `claude/wizardly-allen-z1pay2`. Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (pushed; written on Linux, the IPA job compiles; owner to check on phone)
- #21-24 Lyrics: "Paste lyrics" placeholder in Attach Lyrics; star moved from the pane into Attach Lyrics' top bar; Cancel removed; timing offset buttons are `.glassPill`; reload shows a check (found) or an X (none) and fades back (`LyricReload`, Core/Lyrics, `LyricReloadTests`).
- Stale lyrics (SS by King Carson): Attach Lyrics is tied to the song it was opened for; the pane shows a sheet only on the song it was looked up for (`LyricReload.shows`).
- #33: after a swipe skip, the title holds while the song loads (`SongLoading`) instead of gliding back after 2.5 s.
- #27: comment button no longer pulled 4 pt toward the star; backend made `SongCommentCountButton` hug its content (claude/fix-backend 5fd2adc7).
- #37: dark band behind the status bar on the full-screen tall cover.
- #43: tall cover kept per album + lead artist + disc (`TallCoverKey`, Core/NowPlaying, `TallCoverKeyTests`). Playback dropped its duplicate rule.
- #26: Queue › History's Clear is a 16 pt trash glyph, so the row no longer clips; ••• menu "Add" reads "Add to Playlist" (`np-menu-add.test.sh` updated).
- #42: progress bar row slides with the song swipe; the next song's bar slides in.

## Not done
- #25 (top padding in Now Playing / Lyrics / Queue): every offset is unchanged since September; needs phone screenshots.
- Section 1 #90 (speed marks toggle): request unclear, not built.

## Merge steps for the manager
- After merging claude/fix-library: add `disc: track.coverDisc` to `Covers.albumMotionNow` and `Covers.albumMotion` in NowPlayingView's tall-cover task.
- Playback changes TrackInfoPopoverView.swift:143 (Source line) on its branch; chrome changes QueueTabView.swift (`.fadingTitleBar("Queue")`) on its branch, both with this writer's OK.

## Open
- `scripts/tests/ci-last-green.test.sh` fails on the base branch too (Gate run 49460625947), not from this branch.
- Next: when CI on the last push is green, send "DONE nowplaying" to the manager.
