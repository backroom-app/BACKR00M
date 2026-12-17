import pathlib
import sys

ALLOWED = {
    ("Core/Playback/PlainReason.swift", "protocol ListenerFacingError: Error {}"): "the protocol",
    ("Core/Playback/PlainReason.swift", 'if error is ListenerFacingError { return Notice.error(error) ?? "Something went wrong while loading the song." }'): "PlainReason.playFailure shows such an error's own words",
    ("Backend/Playback/PlaybackCoordinator.swift", "struct PlaybackError: LocalizedError, Equatable, ListenerFacingError {"): "the player's own failures, written for the listener",
    ("Backend/Modules/ModuleEngine.swift", "enum ModuleError: LocalizedError, ListenerFacingError {"): "a module's failure, named with its cause (owner #44: the error names the module and the cause)",
    ("Backend/Playback/PlayedSources.swift", "extension PlaybackResolver.ResolveError: ListenerFacingError {}"): "no full-length source or match, written for the listener (owner #44)",
    ("Core/Playback/PlayedSource.swift", "struct PreviewRefused: ListenerFacingError, LocalizedError {"): "only a 30-second preview exists, which is never played (owner #45)",
    ("Core/Playback/StallWatch.swift", "struct StallError: ListenerFacingError, LocalizedError {"): "the song stopped loading and recovery gave up (owner #46)",
    ("Core/Playback/SourceBlock.swift", "struct Blocked: ListenerFacingError, LocalizedError {"): "YouTube is blocking playback on this network and the other modules were tried, said in fixed words (owner, Dec 16)",
    ("Core/Playback/OfflineCopyHint.swift", "hasStreams && !(error is ListenerFacingError)"): "reads it, adopts nothing: a source's own words get no saved-streams line under them (owner, Dec 16)",
}


def main(root):
    base = pathlib.Path(root)
    files = sorted(base.rglob("*.swift")) if base.is_dir() else []
    if not files:
        print(f"FAIL: no Swift files under {root}")
        return 1
    seen = set()
    bad = 0
    for path in files:
        rel = path.relative_to(base).as_posix()
        for number, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
            if "ListenerFacingError" not in line:
                continue
            key = (rel, line.strip())
            if key in ALLOWED and key not in seen:
                seen.add(key)
                continue
            print(f"FAIL: {rel}:{number} names ListenerFacingError outside its listed places: an error that adopts it has its own words shown to the listener as they are (PlainReason), so each adopter is listed in scripts/tests/listener-facing-error/adopters.py with why")
            bad += 1
    for key in ALLOWED.keys() - seen:
        print(f"FAIL: {key[0]} no longer has: {key[1]}")
        bad += 1
    return 1 if bad else 0


sys.exit(main(sys.argv[1]))
