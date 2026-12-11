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
for f in Missing.swift Cover.swift Black.swift Hosted.swift Popover.swift DarkNested.swift SystemDark.swift HandPicked.swift NestedOnly.swift; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
out=$(scripts/sheet-heights.sh scripts/tests/sheet-fit/uikit 2>&1)
[[ $out == *Grabber.swift* ]] || { print -r -- "a UIKit sheet that sets its own drag bar got through:"; print -r -- "$out"; fail=1 }
grep -A8 'struct AlbumMergerSheet' $app/Views/Album/AlbumMergerView.swift | grep -q 'fitsSheet: true' || { print -r -- "Merge Albums picks half or full from what it shows (fitsSheet: true)"; fail=1 }
awk '/struct NewArtistGroupSheet/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Library/LocalArtistCatalogView.swift | grep -q 'fittedSheetHeights()' || { print -r -- "New Group picks half or full from what it shows"; fail=1 }
grep -q 'CreateView().preferredColorScheme(.dark).fittedSheetHeights()' $app/Views/Settings/BackendSettingsView.swift || { print -r -- "Settings' account sheet opens at its content's height"; fail=1 }
rule=$(awk '/^private struct FittedSheetHeights/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Shared/SheetHeights.swift)
[[ $rule == *'.presentationContentInteraction(.resizes)'* ]] || { print -r -- "The shared sheet rule resizes the sheet before its list scrolls (.presentationContentInteraction(.resizes)), so a growing sheet never fights its list"; fail=1 }
social=$(awk '/^struct SocialSheet:/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Social/SocialProfile.swift)
[[ -z $social || $social == *'.fittedSheetHeights()'* ]] || { print -r -- "Social sheets open at their content's height like every sheet (socialSheet uses .fittedSheetHeights())"; fail=1 }
panels=$(grep -rn 'panelSheetHeights()' $app --include='*.swift' | grep -v '/SheetHeights\.swift:')
[[ $(print -r -- "$panels" | grep -c .) -le 1 && ( -z $panels || $panels == *AlbumEditPanel* || $panels == *LocalAlbumView* ) ]] || { print -r -- "Only the album edit panel is a resizable panel; every other sheet fits its content:"; print -r -- "$panels"; fail=1 }
real=$(scripts/sheet-heights.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
