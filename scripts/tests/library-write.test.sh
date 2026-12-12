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
exit $fail
