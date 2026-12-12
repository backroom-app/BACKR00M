#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
source scripts/tests/lib/library-harness.sh
library_harness $tmpdir
fail=0
print -r -- '' > $tmpdir/main.swift
build() { swiftc -swift-version 6 -o $tmpdir/probe $harness_sources $tmpdir/main.swift "$@" >$tmpdir/build.log 2>&1 }
if ! build; then
  print -r -- "FAIL: the harness does not build without a probe:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
print -r -- "ok: the harness builds"
refused() {
  local name=$1 want=$2 body=$3
  print -r -- "$body" > $tmpdir/probe.swift
  if build $tmpdir/probe.swift; then
    print -r -- "FAIL: $name compiled; it must fail with: $want"; fail=1; return
  fi
  if grep -F 'probe.swift:' $tmpdir/build.log | grep -qF "error: $want"; then
    print -r -- "ok: $name fails with: $want"
  else
    print -r -- "FAIL: $name did not fail with: $want"; grep -m3 'error:' $tmpdir/build.log; fail=1
  fi
}
refused "a token made outside LibraryState.swift" \
  "'LibraryWrite' initializer is inaccessible due to 'fileprivate' protection level" \
  '@MainActor func probe() { _ = LibraryWrite() }'
refused "a token made by an initializer added in another file" \
  "return from initializer without initializing all stored properties" \
  'extension LibraryWrite { init(forged: Int) {} }'
refused "a token made by an initializer that sets the seal" \
  "'sealed' is inaccessible due to 'private' protection level" \
  'extension LibraryWrite { init(forged: Int) { self.sealed = true } }'
refused "a token kept in a global" \
  "'LibraryWrite' initializer is inaccessible due to 'fileprivate' protection level" \
  'nonisolated(unsafe) let probeToken = LibraryWrite()'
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
    print -r -- "ok: every $kind method but the reads ($*) takes a LibraryWrite"
  fi
}
check_store Backroom/Backend/Library/PlaylistStore.swift PlaylistStore playlist restoredPlaylists
check_store Backroom/Backend/Library/FavoritesStore.swift FavoritesStore loadStoredItems stableKey restoredItems isFavorite item
print -r -- 'final class PlaylistStore { func wipe(id: UUID) {} func wipe(_ w: LibraryWrite, x: Int) {} private func quiet() {} }' > $tmpdir/Planted.swift
planted=$(untokened $tmpdir/Planted.swift PlaylistStore)
[[ $planted == wipe ]] || { print -r -- "FAIL: the method check missed a planted write with no token (found: $planted)"; fail=1 }
exit $fail
