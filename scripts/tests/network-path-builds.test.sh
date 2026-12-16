#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
grep -v '^import Network$' $app/Backend/Playback/NetworkPath.swift > $tmpdir/NetworkPath.swift
locked=()
print -r -- 'import os' > $tmpdir/probe.swift
swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1 && locked=($app/Backend/Work/Locked.swift)
swiftc -swift-version 6 -typecheck $tmpdir/NetworkPath.swift $locked \
  scripts/tests/network-path/shims.swift >$tmpdir/build.log 2>&1 \
  || { echo "FAIL the network path watcher (Wi-Fi, Low Data Mode, online) does not compile:"; grep -m5 'error:' $tmpdir/build.log; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: network path builds"
exit $fail
