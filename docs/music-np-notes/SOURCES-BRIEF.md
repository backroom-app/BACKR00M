# Filling the MusicNP sources (shared brief)

The Music.app port (Backroom/Views/MusicNP) reaches everything Backroom has no direct API for through `MusicNP...Source` protocols, each with a static hook (`static weak var source`, `...Hooks.source`, `.shared`, etc.). None is implemented yet, so those parts do nothing. Your job: implement your group's protocols for real and set their hooks.

Rules:
- Write ONE new file only: `Backroom/Views/MusicNP/MusicNPSources<Group>.swift`. Do not edit other files. If a protocol requirement truly cannot be met without editing another file, say so in your reply instead.
- In it: one `@MainActor final class MusicNP<Group>Sources: NSObject, <protocols...>` (or several small classes), plus `extension MusicNPSources { static func install<Group>() { ... } }` that creates the objects, keeps them alive (`static let shared`), and sets every hook. `enum MusicNPSources {}` is declared by the integrator; do not declare it.
- Use Backroom's real code: `PlaybackCoordinator` (grep Backroom/Backend for it: currentTrack, isPlaying, queue, seek, skip, repeat, shuffle), `MusicNPSession.shared.player`, `StartPlayback.album`, `SystemVolume.playerVolume(for:)`, `ImageStore` / `ArtworkView` loaders for artwork, `LyricsService`, `AnimatedArtworkService`, `FileDefaults.shared` for settings (never UserDefaults), `Haptics`, `SafeLog`/`Logger` with `.private` for personal data.
- Where Apple called a private API, call the same one: look at how Backroom/Backend/Support/PrivateSymbol.swift and Views/MCUI reach private selectors (responds(to:) guard, then perform / method(for:) + unsafeBitCast), and fall back to the nearest public behaviour if it doesn't respond.
- Where a value was read from Apple's binary but not given to you, grep docs/music-np-notes (values.md, reads/) and the Ghidra exports under /home/user/ghidra-out before guessing; mark a real guess with `// guess` (the only comment allowed besides `// 0x<addr>`).
- Project rules (CLAUDE.md table) apply: no Task.sleep, timers or asyncAfter; no NSLock/DispatchQueue(label:) (use Work.background/Locked); colors from the shared app colors except inside MusicNP literal ports.
- Be token-thrifty: grep for each protocol's declaration (`awk '/protocol X/,/^}/' file`) and only the Backroom APIs you need. Do not read whole large files.
- Check with `/home/user/tools/swift-6.2.3-RELEASE-ubuntu24.04/usr/bin/swiftc -parse <file>`. No git.
- Reply in at most 6 lines: file, protocols done, any requirement left empty and why.
