# Owners

Which chat owns which part of the app, so work goes to the chat that already knows it. Written Dec 16 from the `Claude-Session` trailers of the commits each branch merged into `claude/build-dec14` (Dec 14-16) and the hand-off docs. A session is the last one that worked the area; older owners are listed where their hand-off is still the best read.

Rules for every chat:

- Read this file before starting. Work only inside your own area.
- Anything outside it (a bug you saw, a guard that blocks you, a file another chat owns) goes to the manager with `send_message`, not into your branch: manager session `session_017c3W6sNFaCHC3JTbrvgDv9`, who merges every branch into `claude/build-dec14`.
- When you start a new area, add a row here in the same commit.

| Area | Session | Branch | Hand-off |
|---|---|---|---|
| Merging, builds, branch order (manager) | session_017c3W6sNFaCHC3JTbrvgDv9 | claude/build-dec14 | docs/HANDOFF-2026-12-14-build-dec14.md |
| Gate, CI, test-first check, maps, scripts/gate | session_017c3W6rW1cPYs5CDekWmkRQ | claude/r6-maintain | docs/GATE-STEPS.md, docs/DEBUG-CHOICES.md |
| Gate fixes (earlier), play failures, YouTube Music source | session_017c3W6qmSnRXEAyNHtit1mx | claude/r6-gate-fixes, claude/r6-ytm-direct | |
| Playback, lock screen | session_017c3W6re1pYZMnUmznYP5Su | claude/fix-playback, claude/lock-screen-state | docs/HANDOFF-2026-12-15-playback.md |
| Play Next swipe | session_017c3W6pNXqwLcwRMXH1kWBX | claude/r6-play-next | |
| Now Playing (art, queue, Go to Album) | session_017c3W6q3VPhaLn4EE1LMwLQ | claude/r6-np-2 | docs/HANDOFF-2026-12-15-fix-nowplaying.md |
| Now Playing song swipe waveform | session_017c3W6rcXmiHKBVEpbFXFrq | claude/r6-np-swipe-waveform | |
| Music bar, bar accessories (page dots, floating rows) | session_017c3W6t3FbM55Nu14p9mTva | claude/floating-one-lane | docs/HANDOFF-2026-12-16-floating-accessories.md |
| Music bar slide on tap | session_017c3W6puDZfYEhpsBYTBiNN | claude/r6-bar-jump | |
| Album and playlist pages, header art toy | session_017c3W6pgaJKuW3Hvg6UecPb | claude/r6-playlist-page | |
| Deluxe as one album | session_017c3W6pdeSDkA3wDdKcTffa | claude/r6-deluxe | |
| Empty Library, playlist hold menu, playing bars | session_017c3W6snTbqptuQxPXzeMUD | claude/r6-empty-library-2 | |
| Library | session_017c3W6rniTC93s12NfPnVBx | claude/fix-library | docs/HANDOFF-2026-12-15-fix-library.md, docs/HANDOFF-2026-12-15-r3-library.md |
| Downloads, loading ring, Live Activity | session_017c3W6pj2tykpnAHRCWAW2o | claude/r6-downloads, claude/r6-download-spinner, claude/r6-spinner-morph, claude/r6-download-live-activity | |
| Downloads (second writer), sign-up | session_017c3W6tvESkfZCc4ebAEqcn | claude/r6-downloads-2, claude/r6-signup | |
| Import Library, Spotify sign-in | session_017c3W6su3EpyrxWQ5SMeF7M | claude/r6-spotify-signin, claude/r5-import-autocontinue | |
| Module security (server lock, review sheet) | session_017c3W6t18MVSTbo361TP6Rq | claude/r5-module-server-lock | docs/HANDOFF-2026-12-15-module-server-lock.md, docs/HANDOFF-2026-12-15-module-security.md |
| App security | session_017c3W6pKoeSsZRDnjuwgrHA | claude/r6-app-security | |
| Module kinds help, moving import, scrobble, Genius, cover art and translation into modules | session_017c3W6pi7ajkf2v5whviZLU | claude/r6-modules-move | |
| Own-server modules (`server` settings, `ModuleServer`), Music Folder and Soulseek modules, module developer guide | session_017c3W6sdyd1SiFGY2zhkpPo | claude/adoring-gauss-bjfufw | docs/MODULES.md |
| Wikipedia module | session_017c3W6qmm8U2Z8dGFkCXqVu | claude/r6-wikipedia-module | |
| Scrobbling | session_017c3W6rUttuPCV5rPMYs9pp | claude/r6-scrobble | |
| Pro, plans sheet | session_017c3W6qntqVpeukzR1aK2sP | claude/r6-pro | |
| Stats, History, Listening Map | session_017c3W6s24P2EUBpj5fHUZGX | claude/r4-map, claude/r4-toolbar-circles | docs/HANDOFF-2026-12-15-history-map.md |
| Speed limit packs (map) | session_017c3W6pPFWSc4bLEDE9g2TX | claude/r6-map-2 | |
| Tracker play art in History | session_017c3W6ttju7SYtSB67VUcWW | claude/r6-history-art | |
| Stats fixes | session_017c3W6twydH4QsD3DSNL4ib | claude/fix-stats | docs/HANDOFF-2026-12-15-fix-stats.md |
| Library history, undo | session_017c3W6qkmqv6zLRx9bduJnP | claude/r4-history | docs/HANDOFF-2026-12-10-history.md |
| Chrome, Stats and Weekly Recap (Dec 14 bug round) | session_017c3W6pkH47MEv9ULEyxEss | claude/bugs-stats-recap | docs/HANDOFF-2026-12-14-chrome-stats-recap.md, docs/HANDOFF-2026-12-15-fix-chrome.md |
| Social, chat, account card | session_017c3W6pKX2VkDYAFvP5JABC | claude/r4-social, claude/r4-chat, claude/r4-account | docs/HANDOFF-2026-12-16-r4-social.md |
| Social fixes (Dec 15) | session_017c3W6rLoDpQ7yvmtrqL4qC | claude/fix-social | docs/HANDOFF-2026-12-15-social-fixes.md |
| Song comments (app) | session_017c3W6q5rXYDjTDrVQEY8H2 | claude/r3-comments | docs/HANDOFF-2026-12-15-r3-comments.md |
| Song comments backend, Supabase functions | session_017c3W6qYNE3Ny4Qx7xyrgLh | claude/fix-backend | docs/HANDOFF-2026-12-15-backend-comments.md |
| Backend security (Supabase, Edge Functions) | session_017c3W6rb6hUn2vtvGopuYQm | claude/r6-backend-security | docs/HANDOFF-2026-12-15-supabase-sync.md |
| Weekly job (pg_cron) | session_017c3W6rkSn9TtcqFRfAj496 | claude/weekly-cron | |
| Security audit fixes (artwork, Lantern) | session_017c3W6t4SY3yL7EKoBMswao | claude/r3-security | docs/HANDOFF-2026-12-15-r3-security.md |
| Clean songs | session_017c3W6rNUS4gJtdRjVdd4oB | claude/r4-clean, claude/r4-clean-b | docs/HANDOFF-2026-12-15-r4-clean.md |
| Speed and caches | session_017c3W6qA6mYLUXmF5MFPNyv | claude/r3-speed-2 | docs/HANDOFF-2026-12-15-r3-speed.md |
| Bug round 3 | session_017c3W6sDS15ZYZhZSRqBxMr | claude/r3-bugs-v2, claude/r3-library-v2 | docs/HANDOFF-2026-12-15-r3-bugs.md |
| Picture edge, Chroma glass | session_017c3W6tUoVdr7XLvbNjnvGA | claude/r6-chroma-glass-edge | docs/HANDOFF-2026-12-16-picture-edge.md |
| Onboarding video | session_017c3W6tSAFZ9GErF7fZKPs8 | claude/r4-onboarding | docs/HANDOFF-2026-12-15-onboarding-video.md |
| Equalizer (Core/Equalizer, the audio tap, Settings › Equalizer) | session_017c3W6tCedsoQMU7h7HUVyg | claude/r6-eq | docs/HANDOFF-2026-12-16-equalizer.md |
| Splitting big files | session_017c3W6q7VzVxwXyrNfr5E6y | claude/split-a | docs/HANDOFF-2026-12-15-split-big-files.md |
| Apple Now Playing port (Views/MCUI) | none active | | docs/mcui-notes/HANDOFF-2026-11-23.md |
