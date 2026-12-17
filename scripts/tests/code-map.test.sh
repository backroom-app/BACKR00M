#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
cp -R scripts/tests/code-map/Backroom scripts/tests/code-map/docs $tmpdir/
fail=0
mkdir -p $tmpdir/docs/map
print -r -- "old map" > $tmpdir/docs/map/INDEX.md
CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py >/dev/null 2>&1 && { print -r -- "a stale map passed"; fail=1 }
CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py --write || fail=1
CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py --check || { print -r -- "a fresh map failed"; fail=1 }
python3 scripts/code-map.py --check $tmpdir || { print -r -- "the root given as an argument was not read"; fail=1 }
want() {
  grep -qF -- "$2" $tmpdir/docs/map/$1 || { print -r -- "$1 is missing: $2"; fail=1 }
}
want Core-Shared.md '### Tune (struct)'
want Core-Shared.md '- `let title: String` (Core/Shared/Tune.swift:2)'
want Core-Shared.md 'Used by 4 files: `Backend/Playback/Player.swift` 1, `Backend/Store/Cache.swift` 1, `Backend/Store/Disk.swift` 1, `Views/Shared/Row.swift` 1'
want Backend-Playback.md '- `func play(_ song: Tune)` (Backend/Playback/Player.swift:3)'
want Backend-Playback.md '### isDownloaded (2 types)'
want Backend-Playback.md '- SongPlayer: `Backend/Playback/Player.swift:2`'
want Core-Shared.md '- Tune: `Core/Shared/Tune.swift:3`'
want INDEX.md '- `isDownloaded` (2): SongPlayer (`Backend/Playback/Player.swift:2`), Tune (`Core/Shared/Tune.swift:3`)'
want App.md 'Uses: TuneRow'
want Jobs.md '- TuneCache: `static func keep(_ tune: Tune)` (line 2); called from `Views/Shared/Row.swift`'
want Jobs.md 'Not built: the file is not there yet.'
want Jobs.md '- `Views/Shared/Row.swift` (1): TuneDisk'
want Jobs.md '- `Backend/Playback/Player.swift` (1): Tune'
want Jobs.md '- Network, Lyrics: touched only where a job needs it.'
want CACHES.md '| TunePages (Store `pages`) | `Backend/Playback/Shelves.swift:5` | String → [String] | 40 in memory | saved in Caches/TunePages, deleted after the default age; fresh while `age < 2 hours` | loaded again by its `load:`'
want CACHES.md '| TuneCovers (Shelf `covers`) | `Backend/Playback/Shelves.swift:11` | String → Data | 8 in memory, oldest added dropped first | memory only'
want CACHES.md '| `misses` | `Backend/Playback/Shelves.swift:12` | waits 1 minute after a miss; the first miss waits nothing |'
want INDEX.md '[CACHES.md](CACHES.md)'
want Jobs.md '- the row'"'"'s own retry loop'
grep -qF -- '- `Views/Shared/SlotRow.swift`' $tmpdir/docs/map/Jobs.md && { print -r -- "a type the front door hands out, named with its outer type, was counted as a loose end"; fail=1 }
grep -qF -- '- `Views/Shared/Grid.swift`' $tmpdir/docs/map/Jobs.md && { print -r -- "a generic parameter named like a job's type was counted as a loose end"; fail=1 }
want Jobs.md '- `Views/Shared/Path.swift` (1): TuneFetcher'
want Jobs.md 'Not counted (from `docs/API.md`): `TuneDisk.folder`: the one path to the tunes'
want Jobs.md 'Not counted (from `docs/API.md`): `TuneKey`: a plain value rule every job shares'
grep -qE -- '^- `Views/Shared/Path.swift` \([0-9]+\): .*TuneDisk' $tmpdir/docs/map/Jobs.md && { print -r -- "a type named only through a member listed under Not counted was counted as a loose end"; fail=1 }
grep -qE -- '^- `Views/Shared/Path.swift` \([0-9]+\): .*TuneKey' $tmpdir/docs/map/Jobs.md && { print -r -- "a type listed under Not counted, or its nested type, was counted as a loose end"; fail=1 }
[[ $(grep -cE -- '^- `Views/Shared/Path.swift` \(' $tmpdir/docs/map/Jobs.md) == 1 ]] || { print -r -- "a file listed in two jobs' folders was not owned by the job that names the file itself"; fail=1 }
grep -qF -- '- `Views/Shared/Row.swift` (1): TuneCache' $tmpdir/docs/map/Jobs.md && { print -r -- "a front door type was counted as a loose end"; fail=1 }
head -1 $tmpdir/docs/map/INDEX.md | grep -qxF 'Loose ends: Cache 1 · Later 4 · Fetch 1 (total 6)' || { print -r -- "INDEX.md does not start with the per-job loose ends"; fail=1 }
grep -qF 'Loose ends: ' $tmpdir/docs/map/network.html || { print -r -- "network.html has no loose ends count"; fail=1 }
grep -q 'hidden' $tmpdir/docs/map/Backend-Playback.md && { print -r -- "a private function was listed"; fail=1 }
grep -qE '<(script|link)[^>]+(src|href)=' $tmpdir/docs/map/network.html && { print -r -- "network.html loads an outside file"; fail=1 }
print -r -- "    func stop() {}" >> $tmpdir/Backroom/Backend/Store/Cache.swift
sed -i.bak 's/^}$//' $tmpdir/Backroom/Backend/Store/Cache.swift && rm -f $tmpdir/Backroom/Backend/Store/Cache.swift.bak
print -r -- "}" >> $tmpdir/Backroom/Backend/Store/Cache.swift
out=$(CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py --check) && { print -r -- "a map out of date with an edited file passed"; fail=1 }
print -r -- "$out" | grep -qF 'Run: python3 scripts/code-map.py --write' || { print -r -- "the check does not say how to rewrite the map"; fail=1 }
CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py --write
grep -qF 'func stop()' $tmpdir/docs/map/Jobs.md || { print -r -- "a new front door function did not show"; fail=1 }
print -r -- "- Later: \`Backroom/Core/Shared/Later.swift\` — folders: \`Backroom/Core\` — now wider" > $tmpdir/docs/API.md
CODE_MAP_ROOT=$tmpdir python3 scripts/code-map.py --check >/dev/null && { print -r -- "a map out of date with docs/API.md passed"; fail=1 }
exit $fail
