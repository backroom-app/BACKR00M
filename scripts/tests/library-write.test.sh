#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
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
    moveBetweenPlaylists: { _, _, _ in }, playlistHistory: { _ in false }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)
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
mkdir -p $tmpdir/graph $tmpdir/located
# Linux has swift-symbolgraph-extract on PATH; macOS keeps it in the Xcode toolchain and needs the SDK named.
if command -v swift-symbolgraph-extract >/dev/null 2>&1; then extract=(swift-symbolgraph-extract)
else extract=(xcrun swift-symbolgraph-extract -sdk "$(xcrun --show-sdk-path)"); fi
if swiftc -swift-version 6 -parse-as-library -emit-module -module-name Harness -emit-module-path $tmpdir/located/Harness.swiftmodule \
    -emit-symbol-graph -emit-symbol-graph-dir $tmpdir/located -symbol-graph-minimum-access-level private $harness_flags $harness_sources >$tmpdir/build.log 2>&1 \
  && $extract -module-name Harness -I $tmpdir/located -I $tmpdir/combine -target $(swiftc -print-target-info | python3 -c 'import json,sys; print(json.load(sys.stdin)["target"]["triple"])') \
    -minimum-access-level private -output-dir $tmpdir/graph >$tmpdir/graph.log 2>&1; then
  python3 - $tmpdir/graph/Harness.symbols.json $tmpdir/located/Harness.symbols.json <<'PY'
import json, re, sys
lock = ("Backroom/Backend/State/LibraryState.swift", "Backroom/Backend/State/LibraryShelf.swift",
        "Backroom/Backend/Library/PlaylistStore.swift", "Backroom/Backend/Library/FavoritesStore.swift")
reads = {"func watch(_ receive: @escaping (Value) -> Void) -> AnyCancellable",
         "func watchChanges(_ receive: @escaping (Value) -> Void) -> AnyCancellable",
         "static func watch<Other>(_ first: LibraryShelf<Value>, and second: LibraryShelf<Other>, _ receive: @escaping (Value, Other) -> Void) -> [AnyCancellable] where Other : Equatable, Other : Sendable"}
rank = {"private": 0, "fileprivate": 1, "internal": 2, "package": 3, "public": 4, "open": 5}
graph = json.load(open(sys.argv[1]))["symbols"]
located = {s["identifier"]["precise"]: s for s in json.load(open(sys.argv[2]))["symbols"]}
def text(fragments): return "".join(f["spelling"] for f in fragments)
def file_of(symbol):
    uri = located.get(symbol["identifier"]["precise"], {}).get("location", {}).get("uri", "")
    return next((f for f in lock if uri.endswith(f)), None)
homes = {tuple(s["pathComponents"]): file_of(s) for s in graph if file_of(s)}
def where(symbol):
    path = tuple(symbol["pathComponents"])
    return file_of(symbol) or next((homes[path[:depth]] for depth in range(len(path) - 1, 0, -1) if path[:depth] in homes), None)
types = {}
for symbol in graph:
    if where(symbol) and symbol["kind"]["identifier"] in ("swift.struct", "swift.class", "swift.enum", "swift.protocol", "swift.actor"):
        types[tuple(symbol["pathComponents"])] = symbol["accessLevel"]
bad, seen = [], {"vars": 0, "shelf": 0, "params": 0}
for symbol in graph:
    file, kind, path = where(symbol), symbol["kind"]["identifier"], symbol["pathComponents"]
    if not file or kind == "swift.var":
        continue
    name = ".".join(path)
    declaration = text(symbol.get("declarationFragments", []))
    head = re.sub(r"^(@\w+(\([^)]*\))?\s+)*", "", declaration)
    if kind in ("swift.property", "swift.type.property", "swift.subscript"):
        seen["vars"] += 1
        accessors = re.search(r"\{([^{}]*)\}\s*$", declaration)
        settable = ("set" in accessors.group(1).split()) if accessors else re.search(r"(^|\s)var\s", head) is not None
        if settable:
            setter = symbol["accessLevel"]
            limited = re.search(r"\b(private|fileprivate|internal|package|public)\(set\)", declaration)
            if limited and rank[limited.group(1)] < rank[setter]:
                setter = limited.group(1)
            for depth in range(1, len(path)):
                outer = types.get(tuple(path[:depth]))
                if outer and rank[outer] < rank[setter]:
                    setter = outer
            if rank[setter] >= rank["internal"]:
                bad.append(f"{file}: {name} can be set from other files ({setter} setter): {declaration}; make it a let or give it a private setter")
    signature = located.get(symbol["identifier"]["precise"], symbol).get("functionSignature")
    tokens = []
    for parameter in (signature or {}).get("parameters", []):
        fragments = parameter.get("declarationFragments", [])
        if any(f.get("spelling") == "LibraryWrite" and f.get("kind") == "typeIdentifier" for f in fragments):
            seen["params"] += 1
            kind_of = re.sub(r"^[^:]*:\s*", "", text(fragments)).strip()
            tokens.append(kind_of)
            if kind_of != "borrowing LibraryWrite":
                bad.append(f"{file}: {name} takes its LibraryWrite as `{kind_of}`; a token parameter is `borrowing LibraryWrite`")
    if path[0] == "LibraryShelf" and symbol["accessLevel"] not in ("private", "fileprivate"):
        writes = kind in ("swift.method", "swift.type.method", "swift.func", "swift.init", "swift.func.op", "swift.method.op") or \
                 (kind == "swift.subscript" and "set" in (re.search(r"\{([^{}]*)\}\s*$", declaration) or [None, ""])[1].split())
        if writes:
            seen["shelf"] += 1
            if "borrowing LibraryWrite" not in tokens and head not in reads:
                bad.append(f"{file}: {name} is a LibraryShelf {kind.replace('swift.', '')} with no `borrowing LibraryWrite` parameter: {declaration}")
for line in bad:
    print("FAIL: " + line)
if not bad:
    print(f"ok: the symbol graph of the four locked files has no var settable from another file ({seen['vars']} properties and subscripts),"
          f" every LibraryShelf func, init and subscript setter but the three watches takes a LibraryWrite ({seen['shelf']}),"
          f" and every LibraryWrite parameter is borrowing ({seen['params']})")
if not all(seen.values()):
    print(f"FAIL: the symbol graph check saw nothing to check: {seen}")
sys.exit(1 if bad or not all(seen.values()) else 0)
PY
  (( $? == 0 )) || fail=1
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
    if len(path) < 2 or path[0] not in roots or symbol["accessLevel"] in ("private", "fileprivate"):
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
mkdir -p $tmpdir/moved
cat > $tmpdir/moved/main.swift <<'SWIFT'
import Combine
import Foundation
MainActor.assumeIsolated {
    func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id), trackNumber: 1)
    }
    let favorites = FavoritesStore.shared
    LibraryState.shared.apply(.favoriteToggled(song("m.s")))
    LibraryState.shared.apply(.favoriteToggled(song("m.o")))
    let file = URL(fileURLWithPath: "/private/var/mobile/Containers/Data/Application/A/Documents/A/B/01 s.m4a")
    LibraryState.shared.apply(.streamDownloaded(streamIDs: ["m.s"], as: FavoriteMove.copy(of: song("m.s"), at: file)), reported: false)
    print("store \(favorites.songIDs.sorted()) \(favorites.storedItems.map(\.id))")
    print("state \(LibraryState.shared.favoriteOrder) \(LibraryState.shared.favoriteSongs.map(\.id))")
    LibraryState.shared.apply(.favoriteToggled(FavoriteMove.copy(of: song("m.s"), at: URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/B/Documents/A/B/01 s.m4a"))))
    print("starred again \(favorites.songIDs.sorted()) \(LibraryState.shared.favoriteOrder)")
}
SWIFT
cat > $tmpdir/moved/expected <<'TEXT'
store ["local.Documents/A/B/01 s.m4a", "m.o"] ["m.o", "local./private/var/mobile/Containers/Data/Application/A/Documents/A/B/01 s.m4a"]
state ["m.o", "local./private/var/mobile/Containers/Data/Application/A/Documents/A/B/01 s.m4a"] ["m.o", "local./private/var/mobile/Containers/Data/Application/A/Documents/A/B/01 s.m4a"]
starred again ["m.o"] ["m.o"]
TEXT
if swiftc -swift-version 6 $harness_flags $harness_sources $tmpdir/moved/main.swift -o $tmpdir/moved/run >$tmpdir/build.log 2>&1; then
  if $tmpdir/moved/run | diff $tmpdir/moved/expected - >$tmpdir/moved/diff; then
    print -r -- "ok: a starred streamed song, once downloaded, is one favorite on its file in the real store and the state, in its place, and a star tap on the file unstars it"
  else
    print -r -- "FAIL: a downloaded favorite does not follow its file in the real store:"; cat $tmpdir/moved/diff; fail=1
  fi
else
  print -r -- "FAIL: the downloaded favorite program does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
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
