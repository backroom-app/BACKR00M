#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
core=$(cat Backroom/Core/Stats/WeeklyRecapNotice.swift)
[[ $core == *'static func merged(_ local: [PastRecap], _ remote: [PastRecap]) -> [PastRecap]'* ]] \
  || { print -r -- "FAIL Past Recaps from the phone and from the cloud merge in Core by id, newest first, no doubles (PastRecaps.merged; owner, Dec 14)"; fail=1 }
[[ $core == *'static func unsent(_ local: [PastRecap], remote: [PastRecap]) -> [PastRecap]'* ]] \
  || { print -r -- "FAIL which phone recaps still go up to the cloud is decided in Core (PastRecaps.unsent)"; fail=1 }
grep -q 'func mergesByIDNewestFirst' Tests/BackroomCoreTests/PastRecapsSyncTests.swift 2>/dev/null || { print -r -- "FAIL the Past Recaps merge has no tests (PastRecapsSyncTests)"; fail=1 }
exit $fail
