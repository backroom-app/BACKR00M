#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
h=$app/Backend/History
c=$app/Core/History
fail=0
detail=$app/Views/History/SessionDetailView.swift
grep -qF 'HistoryText.queueLeft(' $detail || { print -r -- "FAIL the session page does not take the left-in-queue wording from HistoryText.queueLeft"; fail=1 }
grep -qE '"Up Next When Saved"|"Queue"' $detail && { print -r -- "FAIL the session page still names its unplayed queue in its own words"; fail=1 }
grep -qF 'StatNumberRow(numbers: HistoryText.numbers(' $detail || { print -r -- "FAIL the session page does not show its numbers in the Stats four-number row (StatNumberRow with HistoryText.numbers)"; fail=1 }
grep -qE 'LabeledContent\("(Started|Ended|Listening|Songs in Queue)"' $detail && { print -r -- "FAIL the session page still lists its numbers as plain rows"; fail=1 }
grep -qF 'StatNumberRow(numbers:' Backroom/Views/Stats/RadioView.swift || { print -r -- "FAIL the Stats header does not use the shared StatNumberRow"; fail=1 }
row=$(awk '/^struct HistorySongRow: View \{$/ { on = 1 } on { print } on && /^}$/ { exit }' Backroom/Views/History/HistoryPieces.swift)
print -r -- "$row" | grep -qE 'ArtworkView\(.*fit: \.card\)' || { print -r -- "FAIL song art in History boxes does not follow the box's corner (ArtworkView fit: .card)"; fail=1 }
grep -A1 'case .inBox(let inset):' Backroom/Core/Shared/Picture.swift | grep -qF 'Design.List.boxCorner - inset' || { print -r -- "FAIL Picture.corner(_:.inBox) is not the list box's corner less the inset"; fail=1 }
grep -qE 'pictureBoxRow\(\.historyRow' Backroom/Views/History/HistorySongSection.swift || { print -r -- "FAIL History rows take their padding from their own numbers instead of the shared row look (.pictureBoxRow(.historyRow))"; fail=1 }
out=$tmpdir/session-page-test
if ! swiftc -swift-version 6 -o "$out" $c/HistoryModels.swift $c/ListeningSession.swift $c/OperationText.swift $c/HistoryText.swift \
  scripts/tests/session-page/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the session page test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
