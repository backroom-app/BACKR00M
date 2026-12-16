# Hand-off: own-server modules, Music Folder, Soulseek (Dec 16)

Branch `claude/adoring-gauss-bjfufw` (started from `claude/intelligent-brown-pag8o4`). Session `session_017c3W6sdyd1SiFGY2zhkpPo`. Developer guide: `docs/MODULES.md`.

## What the owner asked (Dec 16)

- Let someone make a Soulseek module; modules live on GitHub only.
- Debug builds come with modules; the App Store build comes with none. Add Module keeps taking any https link (owner's pick).
- Docs for how to make a module.
- Working modules: Soulseek (separate), and one that connects to a music folder or server, including a Mac, with a setup that is "super easy and transparent". No Jellyfin/Navidrome (not a video player). Scope ends there.
- Ogg/Opus playback goes on the TODO.

## Done

| What | Where | Proof |
|---|---|---|
| A `server` setting: an address the user types; reached on exactly that scheme, host and port; plain http only on the home network; a module's default never counts | `Core/Modules/ModuleServer.swift`, `ModuleHosts` (`servers:` overloads), `ModuleEngine.callContext` | `ModuleServerTests`, `ModuleHostsTests`, `module-server-lock.test.sh` |
| Keys can be sent to that server only (`sendsTo: ['<server setting key>']`) | `ModuleSecrets` (`places(of:)`, `sendsTo(…servers:)`) | `ModuleSecretsTests`, `module-secrets-wiring.test.sh` |
| Headers handed back with a stream or download link on that server are kept for that server only and added by `URLRequest(url:bytes:)`; those links play and download through `StreamAssetLoader` / `RangedDownload` with the file's own type | `ModuleServerHeaders` (Core), `Backend/Modules/ModuleServerKeys.swift`, `HTTPRange.swift`, `StreamAssetLoader.isGated` | `ModuleServerTests`, `ranged-download-size.test.sh` (stand-in) |
| `pending` answers: Backroom asks again within `ModuleWait` (1–30 s steps, ten minutes in all) | `ModuleEngine.ready` | `ModuleServerTests` |
| Settings draws a URL field for `server` settings, with the reason an address is refused | `ModulesView.swift` | not compiled (Linux) |
| Install review says a module talks to the server you type | `ModuleReview.of(…asksForServer:)` | `ModuleReviewTests` |
| `NSAllowsLocalNetworking` (home network http only); local network prompt text updated | `Info.plist`, `scripts/app-network-guard.sh` still refuses every wider ATS exception | `app-network-guard.test.sh` |
| Default modules install by themselves only in Debug | `DefaultModules.comeWithTheApp`, `ModuleRegistry.installDefaults` | `DefaultModulesTests`, `default-modules-wiring.test.sh` |
| Music Folder module + `share-music.command` (Caddy 2.10.2, SHA-512 pinned, read-only, random key in the address, keeps the Mac awake, stops when the window closes) | `modules/music-folder/` | `music-folder-module.test.sh`; checked against a real Caddy 2.10.2 on Linux with the script's exact Caddyfile |
| Soulseek module (slskd: search, enqueue, pending with progress, file from the shared downloads folder) | `modules/soulseek/` | `soulseek-module.test.sh` (stand-in slskd) |
| CLAUDE.md rules 177 and 80 updated, OWNERS row, TODO item | | |

## Not checked (owner or Mac)

- **Nothing iOS-only was compiled** (Linux): `ModuleEngine`, `ModulesView`, `HTTPRange`, `StreamAssetLoader`, `OfflineDownloadManager`, `ModuleRegistry` edits parse and lint clean only. Run the Mac list / IPA build first.
- `share-music.command` was not run on a Mac (scutil, ipconfig, caffeinate, shasum, Gatekeeper's right-click Open). Its Caddyfile was run on Linux.
- The Soulseek module was never run against a real slskd. Field names come from slskd's source (Search, Response, File, Transfer; enums as strings). Not verified: where slskd puts a finished file inside its downloads folder; the module tries `<folder>/<file>`, `<file>`, `<user>/<folder>/<file>`.
- Whether iOS really allows `http://` to a LAN address with `NSAllowsLocalNetworking`, and the local network prompt, on a phone.
- The planted-bug rows for this work (10 rows in `scripts/mutations.tsv`): all ten are killed. One first survived (a key sent to every server setting); `aKeyThatNamesOneServerSettingSkipsTheOthers` now catches it.

## Next

1. Owner: create public repos `backroom-app/music-folder` and `backroom-app/soulseek` and move each `modules/<name>/` folder there as the root (the READMEs already give those raw addresses). Then add them to the Debug catalog in `ModuleRegistry` if they should come with Debug builds.
2. Build on the Mac; on the phone: run the share script, add Music Folder, play and download a song; then slskd + Soulseek.
3. Ogg/Opus (TODO, "Own-server modules").
4. Optional: show `pending` progress on the loading ring (the module sends `progress`; the app ignores it today).
