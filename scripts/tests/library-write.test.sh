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
  print -r -- "import Foundation
$body" > $tmpdir/probe.swift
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
refused "the disk writer called from another file" \
  "'disk' is inaccessible due to 'fileprivate' protection level" \
  '@MainActor func probe(_ id: UUID) { LibraryWriter.disk.deletePlaylist(id) }'
refused "a second state on the disk writer" \
  "'disk' is inaccessible due to 'fileprivate' protection level" \
  '@MainActor func probe() -> LibraryState { LibraryState(writer: .disk) }'
refused "a token kept for later by a method that was handed one" \
  "implicit conversion to 'LibraryWrite?' is consuming" \
  'final class Stash { var kept: LibraryWrite?; func keep(_ write: borrowing LibraryWrite) { kept = write } }'
refused "a token copied out of a borrow" \
  "'copy' cannot be applied to noncopyable types" \
  'func probe(_ write: borrowing LibraryWrite) { let kept = copy write; _ = kept }'
refused "a playlist delete with no token (the harness store has the real signature, which LibraryState.swift calls)" \
  "missing argument for parameter #1 in call" \
  '@MainActor func probe(_ id: UUID) { PlaylistStore.shared.delete(id: id) }'
refused "a favorite toggle with no token (the harness store has the real signature, which LibraryState.swift calls)" \
  "missing argument for parameter #1 in call" \
  '@MainActor func probe(_ item: MediaItem) { FavoritesStore.shared.toggle(item) }'
exit $fail
