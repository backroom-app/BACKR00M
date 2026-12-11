#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
h=Backroom/Backend/History
fail=0
detail=Backroom/Views/History/SessionDetailView.swift
grep -qF 'HistoryText.queueLeft(' $detail || { print -r -- "FAIL the session page does not take the left-in-queue wording from HistoryText.queueLeft"; fail=1 }
grep -qE '"Up Next When Saved"|"Queue"' $detail && { print -r -- "FAIL the session page still names its unplayed queue in its own words"; fail=1 }
out=$tmpdir/session-page-test
if ! swiftc -swift-version 6 -o "$out" $h/HistoryModels.swift $h/ListeningSession.swift $h/OperationText.swift $h/HistoryText.swift \
  scripts/tests/session-page/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the session page test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
