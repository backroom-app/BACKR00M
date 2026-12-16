#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
source scripts/tests/lib/library-harness.sh
library_harness $tmpdir
out=$tmpdir/library-apply-test
if ! swiftc -swift-version 6 $harness_flags -o "$out" $harness_sources scripts/tests/library-apply/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library apply test does not build:"; grep -m8 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out"
