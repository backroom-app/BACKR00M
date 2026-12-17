# Port brief (every port helper reads this first)

Goal: port Apple's iOS 27 Music.app Now Playing player (its own UIKit code, not MediaCoreUI) into Backroom, unit by unit, from Ghidra decompiles. This is the same kind of literal port as `Backroom/Views/MCUI`; read two or three files there to see the style.

Sources
- Your unit's row in `docs/music-np-notes/PLAN.md` (section 3) lists the addresses.
- Decompiled code: `/home/user/ghidra-out/np/<addr without 0x>.c`, else `/home/user/ghidra-out/open4a/`, `/home/user/ghidra-out/palette/` (`grep -l` by address if needed).
- Notes: `docs/music-np-notes/reads/*.md`, `docs/music-np-notes/values.md` (verified constants).
- Class layouts and field names: `/home/user/ghidra-out/music-classdump.h`, `/home/user/ghidra-out/music-ivars.tsv`.

Rules
- Write only your own files: `Backroom/Views/MusicNP/<Name>.swift` (one or a few files, named for what they hold). Never edit any other file. Never run git.
- Types are Apple's class names with the prefix `MusicNP` (NowPlayingViewController -> `MusicNPNowPlayingViewController`). Fields and methods keep Apple's names exactly (never `f_0x..`).
- A class is defined (with all its stored properties, from music-ivars.tsv) by the lowest-numbered unit in PLAN.md that lists its addresses; every other unit adds methods in `extension MusicNP<Class>` in its own file. If you need a class another unit defines, use it by that name and don't define it.
- Each ported function starts with `// 0x<address>`. No other comments.
- Values exactly as in the binary (springs, durations, curves, sizes). Raw numbers are fine here (this folder has the MCUI exemptions).
- Swift 6, UIKit, `@MainActor` on view and controller types. No `Task.sleep`, no timers to cover timing.
- Backroom hooks: playback state and commands come from `PlaybackCoordinator`; songs start only through `StartPlayback`; volume through `SystemVolume.playerVolume(for:)`. Where Apple calls a private or MusicKit API Backroom doesn't have, write the call against a small protocol in your file named `MusicNP<Unit>Source` and note it in your reply.
- Check syntax: `/home/user/tools/swift-6.2.3-RELEASE-ubuntu24.04/usr/bin/swiftc -parse <file>` must print nothing.

Reply in at most 4 lines: files written, what is ported, what was left out and why.
