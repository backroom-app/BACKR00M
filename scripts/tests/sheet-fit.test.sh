#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=Backroom
{ print -r -- 'import Foundation'
  awk '/^enum SheetFit/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Shared/SheetHeights.swift
} > $tmpdir/SheetFit.swift
swiftc -suppress-warnings -o $tmpdir/sheet-fit $tmpdir/SheetFit.swift scripts/tests/sheet-fit/main.swift 2>&1 || exit 1
$tmpdir/sheet-fit || exit 1
fail=0
out=$(scripts/sheet-heights.sh scripts/tests/sheet-fit/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/sheet-heights.sh scripts/tests/sheet-fit/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Missing.swift Cover.swift Black.swift Hosted.swift Popover.swift; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
out=$(scripts/sheet-heights.sh scripts/tests/sheet-fit/uikit 2>&1)
[[ $out == *Grabber.swift* ]] || { print -r -- "a UIKit sheet that sets its own drag bar got through:"; print -r -- "$out"; fail=1 }
grep -A8 'struct AlbumMergerSheet' $app/Views/Album/AlbumMergerView.swift | grep -q 'fitsSheet: true' || { print -r -- "Merge Albums picks half or full from what it shows (fitsSheet: true)"; fail=1 }
awk '/struct NewArtistGroupSheet/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Library/LocalArtistCatalogView.swift | grep -q 'fittedSheetHeights()' || { print -r -- "New Group picks half or full from what it shows"; fail=1 }
grep -q 'CreateView().preferredColorScheme(.dark).sheetHeights(\[.medium, .large\])' $app/Views/Settings/BackendSettingsView.swift || { print -r -- "Settings' Sign In opens as a half sheet that can grow"; fail=1 }
real=$(scripts/sheet-heights.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
