#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
source scripts/tests/lib/library-harness.sh
library_harness $tmpdir real || exit 1
fail=0
probes=$harness_probes
table=scripts/library-write-probes.tsv
check() { swiftc -swift-version 6 -parse-as-library -wmo -module-name Probe -emit-sil -o /dev/null $harness_flags $harness_sources "$@" >$tmpdir/build.log 2>&1 }
if ! check; then
  print -r -- "FAIL: the real stores, shelf and state do not build without a probe:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
print -r -- "ok: the real LibraryState, LibraryShelf, PlaylistStore and FavoritesStore build"

check -D LIBRARY_WRITE_PROBES $probes
errors=$(grep -E '^[^ ].*: error: ' $tmpdir/build.log | sort -u)
other=$(print -r -- "$errors" | grep -v "${probes:t}:" | grep -v '^$')
[[ -z $other ]] || { print -r -- "FAIL: the probe build fails outside the probe file:"; print -r -- "$other" | head -10; fail=1 }
listed=(${(f)"$(cut -f1 $table)"})
declared=(${(f)"$(grep -oE 'func [A-Za-z]+' $probes | cut -d' ' -f2)"})
for name in $declared; do
  (( ${listed[(Ie)$name]} )) || { print -r -- "FAIL: $name in $probes has no row in $table"; fail=1 }
done
(( ${#listed} == ${#declared} )) || { print -r -- "FAIL: $table has ${#listed} rows, $probes declares ${#declared} probes"; fail=1 }
while IFS=$'\t' read -r name want; do
  line=$(grep -nw -- "$name" $probes | head -1 | cut -d: -f1)
  [[ -n $line ]] || { print -r -- "FAIL: $name is not in $probes"; fail=1; continue }
  if print -r -- "$errors" | grep -F "${probes:t}:$line:" | grep -qF "error: $want"; then
    print -r -- "ok: $name is refused: $want"
  else
    print -r -- "FAIL: $name (line $line) compiled or failed otherwise; it must fail with: $want"
    print -r -- "$errors" | grep -F "${probes:t}:$line:" | head -3; fail=1
  fi
done < $table

refused() {
  local name=$1 want=$2 body=$3
  print -r -- "import Foundation
$body" > $tmpdir/probe.swift
  if check $tmpdir/probe.swift; then
    print -r -- "FAIL: $name compiled; it must fail with: $want"; fail=1; return
  fi
  if grep -F 'probe.swift:' $tmpdir/build.log | grep -qF "error: $want"; then
    print -r -- "ok: $name fails with: $want"
  else
    print -r -- "FAIL: $name did not fail with: $want"; grep -m3 'error:' $tmpdir/build.log; fail=1
  fi
}
refused "a token made by an initializer added in another file" \
  "return from initializer without initializing all stored properties" \
  'extension LibraryWrite { init(forged: Int) {} }'
refused "a token made by an initializer that sets the seal" \
  "'sealed' is inaccessible due to 'private' protection level" \
  'extension LibraryWrite { init(forged: Int) { self.sealed = true } }'
refused "a token kept in a global" \
  "'LibraryWrite' initializer is inaccessible due to 'fileprivate' protection level" \
  'nonisolated(unsafe) let probeToken = LibraryWrite()'
refused "a token kept for later by a method that was handed one" \
  "implicit conversion to 'LibraryWrite?' is consuming" \
  'final class Stash { var kept: LibraryWrite?; func keep(_ write: borrowing LibraryWrite) { kept = write } }'
refused "a token copied out of a borrow" \
  "'copy' cannot be applied to noncopyable types" \
  'func probe(_ write: borrowing LibraryWrite) { let kept = copy write; _ = kept }'
refused "a view that sets the shown playlists without the store" \
  "type 'LibraryChange' has no member 'playlists'" \
  '@MainActor func probe() { LibraryState.shared.apply(.playlists([])) }'
refused "a view that sets the shown favorites without the store" \
  "type 'LibraryChange' has no member 'favorites'" \
  '@MainActor func probe() { LibraryState.shared.apply(.favorites([], kept: [])) }'
refused "a mirror value made outside LibraryState.swift" \
  "'LibraryMirror' initializer is inaccessible due to 'fileprivate' protection level" \
  '@MainActor func probe() { LibraryState.shared.apply(.mirrored(LibraryMirror(.playlists([])))) }'
refused "a mirror value made by an initializer added in another file" \
  "'shown' is inaccessible due to 'fileprivate' protection level" \
  'extension LibraryMirror { init(forged: [UserPlaylist]) { self.shown = .playlists(forged) } }'
cat > $tmpdir/main.swift <<'SWIFT'
import Foundation
func report(_ name: String, _ mirror: Mirror) {
    var labels = mirror.children.map { $0.label ?? "?" }
    var up = mirror.superclassMirror
    while let next = up { labels += next.children.map { $0.label ?? "?" }; up = next.superclassMirror }
    print(labels.isEmpty ? "ok: Mirror finds no child on \(name)" : "FAIL: Mirror reaches \(labels.joined(separator: ", ")) on \(name)")
}
let writer = LibraryWriter(
    tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in }, unmerge: { _ in },
    removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in }, renamePlaylist: { _, _ in }, deletePlaylist: { _ in },
    reorderPlaylist: { _, _ in }, createPlaylist: { _, _ in }, addToPlaylist: { _, _ in },
    moveBetweenPlaylists: { _, _, _ in }, playlistHistory: { _ in false })
MainActor.assumeIsolated {
    report("LibraryState.shared", Mirror(reflecting: LibraryState.shared))
    report("a LibraryWriter", Mirror(reflecting: writer))
    report("PlaylistStore.shared.shelf", Mirror(reflecting: PlaylistStore.shared.shelf))
    report("FavoritesStore.shared.songIDShelf", Mirror(reflecting: FavoritesStore.shared.songIDShelf))
    report("a SavedRead", Mirror(reflecting: SavedRead<[UserPlaylist]>("Playlists.json", format: .json)))
}
SWIFT
if swiftc -swift-version 6 $harness_flags $harness_sources $tmpdir/main.swift -o $tmpdir/mirrors >$tmpdir/build.log 2>&1; then
  $tmpdir/mirrors > $tmpdir/mirrors.out 2>&1
  cat $tmpdir/mirrors.out
  grep -q '^FAIL' $tmpdir/mirrors.out && fail=1
  (( $(grep -c '^ok: Mirror' $tmpdir/mirrors.out) == 5 )) || { print -r -- "FAIL: the Mirror probe did not report all five"; fail=1 }
else
  print -r -- "FAIL: the Mirror probe does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
fi
mkdir -p $tmpdir/graph $tmpdir/paths
if swiftc -swift-version 6 -parse-as-library -emit-module -module-name Harness -emit-module-path $tmpdir/graph/Harness.swiftmodule $harness_flags $harness_sources >$tmpdir/build.log 2>&1 \
  && swift-symbolgraph-extract -module-name Harness -I $tmpdir/graph -I $tmpdir/combine -target $(swiftc -print-target-info | python3 -c 'import json,sys; print(json.load(sys.stdin)["target"]["triple"])') \
    -minimum-access-level internal -output-dir $tmpdir/graph >$tmpdir/graph.log 2>&1; then
  python3 - $tmpdir/graph/Harness.symbols.json > $tmpdir/paths/main.swift <<'PY'
import json, sys
roots = {"LibraryShelf": "LibraryShelf<[UserPlaylist]>", "SavedRead": "SavedRead<[UserPlaylist]>",
         "PlaylistStore": "PlaylistStore", "FavoritesStore": "FavoritesStore", "LibraryState": "LibraryState"}
print("import Foundation")
print("func probe<Root, Value>(_ name: String, _ path: KeyPath<Root, Value>) {")
print('    print(path is ReferenceWritableKeyPath<Root, Value> || path is WritableKeyPath<Root, Value> ? "FAIL: a writable key path to \\(name) forms from another file" : "ok: \\(name) reads through a key path that cannot write")')
print("}")
print("MainActor.assumeIsolated {")
seen = 0
for symbol in json.load(open(sys.argv[1]))["symbols"]:
    path, kind = symbol["pathComponents"], symbol["kind"]["identifier"]
    if len(path) != 2 or path[0] not in roots or kind not in ("swift.property", "swift.type.property"):
        continue
    root = roots[path[0]] + (".Type" if kind == "swift.type.property" else "")
    print(f'    probe("{path[0]}.{path[1]}", \\{root}.{path[1]})')
    seen += 1
print("}")
print(f'print("key path probes: {seen}")')
PY
  if swiftc -swift-version 6 $harness_flags $harness_sources $tmpdir/paths/main.swift -o $tmpdir/paths/run >$tmpdir/build.log 2>&1; then
    $tmpdir/paths/run > $tmpdir/paths.out 2>&1
    grep -v '^ok' $tmpdir/paths.out
    grep -q '^FAIL' $tmpdir/paths.out && fail=1
    grep -q '^key path probes: [1-9]' $tmpdir/paths.out || { print -r -- "FAIL: the key path probe found no property"; fail=1 }
  else
    print -r -- "FAIL: the key path probe does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
  fi
else
  print -r -- "FAIL: the symbol graph of the real stores could not be made:"; grep -m5 'error' $tmpdir/build.log $tmpdir/graph.log; fail=1
fi
if [[ -f $tmpdir/graph/Harness.symbols.json ]]; then
  python3 - $tmpdir/graph/Harness.symbols.json <<'PY'
import json, sys
roots = {"LibraryShelf", "SavedRead", "PlaylistStore", "FavoritesStore", "LibraryState"}
seen, bad = 0, []
for symbol in json.load(open(sys.argv[1]))["symbols"]:
    path = symbol["pathComponents"]
    if len(path) < 2 or path[0] not in roots:
        continue
    seen += 1
    declaration = "".join(f["spelling"] for f in symbol.get("declarationFragments", []))
    if "Published" in declaration:
        bad.append(".".join(path) + ": " + declaration)
for line in bad:
    print("FAIL: a member hands out a Published value, a write handle through assign(to:) on a copy: " + line)
print(f"ok: {seen} members of the library types checked; none hands out a Published value" if not bad and seen else "FAIL: no member checked for a Published value" if not seen else "")
sys.exit(1 if bad or not seen else 0)
PY
  (( $? == 0 )) || fail=1
fi
mkdir -p $tmpdir/watch
cat > $tmpdir/watch/main.swift <<'SWIFT'
import Combine
import Foundation
MainActor.assumeIsolated {
    var log: [String] = []
    let favorites = FavoritesStore.shared
    let c1 = LibraryShelf.watch(favorites.songIDShelf, and: favorites.storedItemShelf) { log.append("favorites \($0.sorted()) \($1.map(\.id))") }
    let c2 = PlaylistStore.shared.shelf.watchChanges { log.append("kick \($0.map(\.name))") }
    func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
    }
    let road = UUID()
    LibraryState.shared.apply(.favoriteToggled(song("m.a")))
    LibraryState.shared.apply(.playlistCreated(id: road, name: "Road"))
    LibraryState.shared.apply(.favoriteToggled(song("m.b")))
    LibraryState.shared.apply(.playlistRenamed(id: road, name: "Road 2"))
    LibraryState.shared.apply(.favoriteToggled(song("m.a")))
    LibraryState.shared.apply(.playlistDeleted(id: road))
    _ = (c1, c2)
    print(log.joined(separator: "\n"))
}
SWIFT
cat > $tmpdir/watch/expected <<'TEXT'
favorites [] []
favorites ["m.a"] []
favorites ["m.a"] ["m.a"]
kick ["Road"]
favorites ["m.a", "m.b"] ["m.a"]
favorites ["m.a", "m.b"] ["m.b", "m.a"]
kick ["Road 2"]
favorites ["m.b"] ["m.b", "m.a"]
favorites ["m.b"] ["m.b"]
kick []
TEXT
if swiftc -swift-version 6 $harness_flags $harness_sources $tmpdir/watch/main.swift -o $tmpdir/watch/run >$tmpdir/build.log 2>&1; then
  if $tmpdir/watch/run | diff $tmpdir/watch/expected - >$tmpdir/watch/diff; then
    print -r -- "ok: the favorites feed and the playlist kicks see the same values in the same order as with Combine's combineLatest and dropFirst"
  else
    print -r -- "FAIL: the shelf watchers' sequence differs from the one recorded with Combine's operators:"; cat $tmpdir/watch/diff; fail=1
  fi
else
  print -r -- "FAIL: the watch sequence program does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
fi
mkdir -p $tmpdir/will
cat > $tmpdir/will/main.swift <<'SWIFT'
import Combine
import Foundation
MainActor.assumeIsolated {
    var log: [String] = []
    let favorites = FavoritesStore.shared
    let playlists = PlaylistStore.shared
    let c1 = favorites.objectWillChange.sink { log.append("favorites will change, still shows \(favorites.songIDs.sorted()) \(favorites.storedItems.map(\.id))") }
    let c2 = playlists.objectWillChange.sink { log.append("playlists will change, still shows \(playlists.playlists.map(\.name))") }
    let c3 = favorites.songIDShelf.watchChanges { log.append("song ids get \($0.sorted()), still shows \(favorites.songIDs.sorted())") }
    func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
    }
    let road = UUID()
    log.append("star m.a")
    LibraryState.shared.apply(.favoriteToggled(song("m.a")))
    log.append("create Road")
    LibraryState.shared.apply(.playlistCreated(id: road, name: "Road"))
    log.append("star m.b")
    LibraryState.shared.apply(.favoriteToggled(song("m.b")))
    log.append("rename Road")
    LibraryState.shared.apply(.playlistRenamed(id: road, name: "Road 2"))
    log.append("unstar m.a")
    LibraryState.shared.apply(.favoriteToggled(song("m.a")))
    log.append("delete Road 2")
    LibraryState.shared.apply(.playlistDeleted(id: road))
    log.append("after: \(favorites.songIDs.sorted()) \(favorites.storedItems.map(\.id)) \(playlists.playlists.map(\.name))")
    _ = (c1, c2, c3)
    print(log.joined(separator: "\n"))
}
SWIFT
cat > $tmpdir/will/expected <<'TEXT'
star m.a
favorites will change, still shows [] []
song ids get ["m.a"], still shows []
favorites will change, still shows ["m.a"] []
create Road
playlists will change, still shows []
star m.b
favorites will change, still shows ["m.a"] ["m.a"]
song ids get ["m.a", "m.b"], still shows ["m.a"]
favorites will change, still shows ["m.a", "m.b"] ["m.a"]
rename Road
playlists will change, still shows ["Road"]
unstar m.a
favorites will change, still shows ["m.a", "m.b"] ["m.b", "m.a"]
song ids get ["m.b"], still shows ["m.a", "m.b"]
favorites will change, still shows ["m.b"] ["m.b", "m.a"]
delete Road 2
playlists will change, still shows ["Road 2"]
after: ["m.b"] ["m.b"] []
TEXT
if swiftc -swift-version 6 $harness_flags $harness_sources $tmpdir/will/main.swift -o $tmpdir/will/run >$tmpdir/build.log 2>&1; then
  if $tmpdir/will/run | diff $tmpdir/will/expected - >$tmpdir/will/diff; then
    print -r -- "ok: each shelf set sends its store's objectWillChange once, before the new value shows, and a shelf watcher gets the new value while the shelf still shows the old one, as with Combine's @Published"
  else
    print -r -- "FAIL: the stores' objectWillChange does not fire once per shelf set before the change shows, or a shelf watcher does not get the new value before it is stored:"; cat $tmpdir/will/diff; fail=1
  fi
else
  print -r -- "FAIL: the objectWillChange program does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
fi
untokened() {
  local file=$1 kind=$2; shift 2
  perl -0777 -ne '
    s/.*?final class '$kind'\b//s;
    while (/((?:@\w+(?:\([^)]*\))?\s+)*)((?:(?:private|fileprivate|nonisolated|static|internal|public|override|final|class)\s+)*)func\s+(\w+)\s*(?:<[^>]*>)?\((.*?)\)\s*(?:async\s*)?(?:throws\s*)?(?:->\s*[^{]*)?\{/gs) {
      my ($mods, $name, $params) = ($2, $3, $4);
      next if $mods =~ /\b(private|fileprivate)\b/;
      print "$name\n" unless $params =~ /\bLibraryWrite\b/;
    }' $file | sort -u | grep -vxF -f <(print -rl -- "$@")
}
check_store() {
  local file=$1 kind=$2; shift 2
  local left=$(untokened $file $kind "$@")
  if [[ -n $left ]]; then
    print -r -- "FAIL: $kind methods that are not reads and take no LibraryWrite (a write takes the token; a read joins this test's list for $kind): ${left//$'\n'/, }"; fail=1
  else
    print -r -- "ok: every $kind method but the reads ($*) takes a LibraryWrite (held by this text check until a store method with no token can write nothing: the shelf's key path, a second SavedFile on the file name)"
  fi
}
check_store Backroom/Backend/Library/PlaylistStore.swift PlaylistStore playlist restoredPlaylists
check_store Backroom/Backend/Library/FavoritesStore.swift FavoritesStore loadStoredItems stableKey restoredItems isFavorite item
print -r -- 'final class PlaylistStore { func wipe(id: UUID) {} func wipe(_ w: LibraryWrite, x: Int) {} private func quiet() {} }' > $tmpdir/Planted.swift
planted=$(untokened $tmpdir/Planted.swift PlaylistStore)
[[ $planted == wipe ]] || { print -r -- "FAIL: the method check missed a planted write with no token (found: $planted)"; fail=1 }
exit $fail
