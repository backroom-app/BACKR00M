#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
bad=scripts/tests/swift6-sil/TaskGroupOnMainActor.swift
good=scripts/tests/swift6-sil/TasksAwaitedInOrder.swift
swiftc -typecheck -swift-version 6 -strict-concurrency=complete $bad >$tmpdir/typecheck.log 2>&1 || { print -r -- "FAIL: the fixture should pass a plain typecheck (that is the gap): $(head -3 $tmpdir/typecheck.log)"; fail=1 }
[[ -x scripts/swift6-sil.sh && -f scripts/swift6-sil/check.py ]] || { print -r -- "FAIL: there is no Swift 6 SIL step (scripts/swift6-sil.sh)"; exit 1 }
grep -qx 'scripts/swift6-sil.sh' scripts/gate/portable.txt || { print -r -- "FAIL: scripts/swift6-sil.sh is not a gate step"; fail=1 }
out=$(scripts/swift6-sil.sh --only $bad 2>&1) && { print -r -- "FAIL: the SIL step passed a task group the region checker cannot check (the Dec 16 iOS build error)"; fail=1 }
[[ $out == *"region"[-\ ]"based isolation checker does not understand"* ]] || { print -r -- "FAIL: the SIL step did not name the region isolation error: ${out[1,300]}"; fail=1 }
out=$(scripts/swift6-sil.sh --only $good 2>&1) || { print -r -- "FAIL: the SIL step refused the fixed pattern: ${out[1,300]}"; fail=1 }
(( fail )) || print -r -- "ok: the Swift 6 SIL step catches the region isolation error that a typecheck misses"
exit $fail
