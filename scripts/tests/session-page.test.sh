#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
h=$app/Backend/History
fail=0
detail=$app/Views/History/SessionDetailView.swift
grep -qF 'HistoryText.queueLeft(' $detail || { print -r -- "FAIL the session page does not take the left-in-queue wording from HistoryText.queueLeft"; fail=1 }
grep -qE '"Up Next When Saved"|"Queue"' $detail && { print -r -- "FAIL the session page still names its unplayed queue in its own words"; fail=1 }
grep -qF 'StatNumberRow(numbers: HistoryText.numbers(' $detail || { print -r -- "FAIL the session page does not show its numbers in the Stats four-number row (StatNumberRow with HistoryText.numbers)"; fail=1 }
grep -qE 'LabeledContent\("(Started|Ended|Listening|Songs in Queue)"' $detail && { print -r -- "FAIL the session page still lists its numbers as plain rows"; fail=1 }
grep -qF 'StatNumberRow(numbers:' Backroom/Views/Stats/RadioView.swift || { print -r -- "FAIL the Stats header does not use the shared StatNumberRow"; fail=1 }
row=$(awk '/^struct HistorySongRow: View \{$/ { on = 1 } on { print } on && /^}$/ { exit }' Backroom/Views/History/HistoryPieces.swift)
print -r -- "$row" | grep -qE 'ArtworkView\(.*cornerRadius: ArtworkView\.corner\([^)]*inBox: VersionRow\.inset\)' || { print -r -- "FAIL song art in History boxes does not follow the box's corner (ArtworkView.corner(_:inBox:) with the row's inset)"; fail=1 }
corner=$(awk '/static func corner\(_ size: CGFloat, inBox inset: CGFloat\)/ { on = 1 } on { print } on && /^    }$/ { exit }' Backroom/Views/Shared/ArtworkView.swift)
print -r -- "$corner" | grep -qF 'Design.List.boxCorner - inset' || { print -r -- "FAIL ArtworkView.corner(_:inBox:) is not the list box's corner less the inset"; fail=1 }
grep -qE 'static let inset: CGFloat = Design\.List\.rowInset' Backroom/Views/History/PlaylistHistoryView.swift || { print -r -- "FAIL History rows keep their own inset instead of the shared list row inset"; fail=1 }
out=$tmpdir/session-page-test
if ! swiftc -swift-version 6 -o "$out" $h/HistoryModels.swift $h/ListeningSession.swift $h/OperationText.swift $h/HistoryText.swift \
  scripts/tests/session-page/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the session page test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
