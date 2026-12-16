# Handoff 2026-12-16: Music.app Now Playing port (replaces the MCUI port target)

READ FIRST in the new chat. Branch: `claude/intelligent-brown-pag8o4` (restarted from
`claude/build-dec14`, the latest branch on Dec 16; old tip kept as a parent only).

## Why
Music.app does NOT use MediaCoreUI's player (the MCUI port, Backroom/Views/MCUI). Music.app's
own player is UIKit code inside Music.app: NowPlayingViewController,
MusicNowPlayingControlsViewController, BottomPlayerViewController (mini bar), NowPlayingQueue*,
lyrics (MusicNowPlayingLyricsViewController + LyricsX SyncedLyrics*), PlayerTimeControl /
NowPlayingBottomScrubber, ArtworkSmartTransition, MorphingMotionArtworkContainer.
Music.app DOES import from MediaCoreUI: the artwork backdrop (Backdrop.CompositeRenderer,
NowPlayingCustomArtworkBackground*), motion artwork, waveform, progress rings, bubble tips.
Owner's Mac (with reverse/, Views/MusicNP and the old plan) was wiped; nothing of that survives.

## Done (confirmed by owner: target is Music.app, iOS 27.0.1 24A446, iPhone 13)
- `scripts/reverse/setup.sh` rebuilds everything on Linux, no Mac: downloads the IPSW from Apple,
  decrypts (key from Apple's server), pulls the dyld shared cache and
  /private/var/staged_system_apps/Music.app, installs Ghidra 12.2 + JDK 25 + swift-demangle.
  Builds `apfsx` (go-apfs + `scripts/reverse/apfsx/decmpfs-stream.patch`). Needs ~45 GB.
- Ghidra project of Music.app's main binary (analysis ~15 min):
  `analyzeHeadless <proj> Music -import <Music.app>/Music` with GHIDRA_HEADLESS_MAXMEM=11G,
  JAVA_HOME=<jdk-25>.
- `scripts/reverse/ghidra/ExportCallTree.java`: decompiles classes matching a regex plus the
  functions they call (depth N), one file per address. Field reads come out with Apple's names
  (`self + Class::field`); `unaff_x20` is Swift self. Functions are stripped: FUN_<addr>.
- Export used: seed regex for NowPlaying/BottomPlayer/MiniPlayer/TransportControls/
  PlayerTimeControl/SyncedLyrics/StaticLyrics/LyricsBackground/ArtworkSmartTransition/
  MorphingMotion, depth 2 = 1580 functions (CarPlay MCD*/CPUI* to be ignored).
- Haiku reading notes, one file per batch: `docs/music-np-notes/reads/*.md` (npvc, controls,
  miniplayer, transition-scrubber, queue, lyrics, other). The six batches stopped mid-way were
  re-read in 5 small parts each (`<batch>-pN.md`); the stopped partial notes are in
  `reads/partial/` and can be deleted once the -pN notes are all in.
- `docs/music-np-notes/values.md`: lazy globals read from their swift_once initializers
  (spring mass 1 / stiffness 300 / damping 40; curve 0.75,0,0.25,1; 50/2048 x width).
- Sonnet is writing `docs/music-np-notes/PLAN.md` (class map, values with addresses, Backroom
  integration as a new NowPlayingHost case in Views/MusicNP, ordered port units tagged
  MECHANICAL or THINK, unread globals, owner questions).

## In flight at handoff (check before redoing)
- 30 Haiku small-part reads and the Sonnet plan were running. Check which `reads/*-pN.md` exist
  (6 batches x 5 parts) and whether PLAN.md exists; redo only missing ones (inputs are in the
  old container only: rebuild with setup.sh + Ghidra + ExportCallTree if the container is new).

## Next
1. Sonnet folds the -pN notes into PLAN.md (mini player, queue, lyrics, controls-3 sections).
2. THINK units go to Opus, MECHANICAL ones to Sonnet/Haiku (owner's rule: Haiku for bulk token
   work, summaries to Sonnet, Sonnet hands thinking work on).
3. Port into Backroom/Views/MusicNP behind a NowPlayingHost case; same rules as MCUI
   (Apple field names, address comments, Swift 6 strict, crashes in unported parts are fine).

## Owner rules learned this chat
- Short plain replies. Use the question tool for questions.
- Speed matters ("work 5x faster"): many small parallel helpers, no per-helper chatter; one
  report when a batch is done.
- Tell him before launching helpers (count). Commit and push notes as they land.

## Update (end of this chat)
- All 30 small reads are in docs/music-np-notes/reads/; reads/partial/ deleted.
- docs/music-np-notes/PLAN.md: 39 port units (19 THINK, 20 MECHANICAL), owner answers at the bottom.
- Next: (1) export and read PLAN.md section 4A open items (mini player to Now Playing presentation, queue/lyrics animator helpers, controls specs table); (2) Sonnet pass folding the -pN notes into PLAN.md; (3) THINK units to Opus, MECHANICAL to Sonnet/Haiku, port into Backroom/Views/MusicNP behind a new NowPlayingHost case.

## Branch base (manager, Dec 16)
- This branch sits on origin/main (rebased onto 497826416), so main can fast-forward to it. Before each handoff: rebase your commits onto the current origin/main, push, and send the manager the commit id.
- origin/main does not have claude/build-dec14's work (Views/MCUI, NowPlayingHost and the rest). Port code needs that base; ask the manager which base to build on before writing app code.
