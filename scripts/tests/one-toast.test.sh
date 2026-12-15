#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/one-toast
fail=0
out=$(ONE_TOAST_BASELINE=$dir/empty.baseline scripts/one-toast.sh $dir/good 2>&1) || { print -r -- "FAIL a quiet error, a gray subtitle or a red button label was flagged as a notice:"; print -r -- "$out"; fail=1 }
out=$(ONE_TOAST_BASELINE=$dir/empty.baseline scripts/one-toast.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "FAIL inline notices passed the guard"; fail=1; fi
for f in OrangeLine RedSection WarningLabel BottomNotice; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
out=$(ONE_TOAST_BASELINE=$dir/listed.baseline scripts/one-toast.sh $dir/bad 2>&1) || { print -r -- "FAIL a listed site was flagged:"; print -r -- "$out"; fail=1 }
empty=$(mktemp -d)
ONE_TOAST_BASELINE=$dir/empty.baseline scripts/one-toast.sh $empty/none >/dev/null 2>&1 && { print -r -- "FAIL the guard passes a folder that is not there (review M13)"; fail=1 }
ONE_TOAST_BASELINE=$dir/empty.baseline scripts/one-toast.sh $empty >/dev/null 2>&1 && { print -r -- "FAIL the guard passes a folder with no Swift files (review M13)"; fail=1 }
rm -rf $empty
out=$(scripts/one-toast.sh 2>&1) || { print -r -- "FAIL the app still has inline notices that push the page down:"; print -r -- "$out"; fail=1 }
app=$PWD/Backroom
toast=$app/Views/Shared/Toast.swift
[[ -f $toast ]] || { print -r -- "FAIL there is no shared toast at $toast"; exit 1 }
grep -qF 'static let warning = "exclamationmark.triangle.fill"' $toast || { print -r -- "FAIL the toast's icon is not the warning sign"; fail=1 }
grep -qF '.glassEffect(' $toast || { print -r -- "FAIL the toast is not Liquid Glass"; fail=1 }
grep -qF '.transition(.move(edge: .top)' $toast || { print -r -- "FAIL the toast does not slide in from the top"; fail=1 }
grep -qF 'ToastPlacement.barBottom()' $toast || { print -r -- "FAIL the toast is not placed below the top bar"; fail=1 }
grep -qF 'navigationBar' $toast || { print -r -- "FAIL the toast does not look for the screen's top bar"; fail=1 }
grep -qF 'func toastTopBar()' $toast || { print -r -- "FAIL screens with their own top bar cannot place the toast below it"; fail=1 }
grep -qF '.toastTopBar()' Backroom/Views/Search/SearchView+Glass.swift || { print -r -- "FAIL Search's own top bar does not place the toast"; fail=1 }
grep -qF '.toast($playError)' Backroom/Views/Stats/RadioView.swift || { print -r -- "FAIL a deleted song on the History page does not show the toast"; fail=1 }
grep -qF 'Toast.show(offer.text' Backroom/Views/History/HistoryPieces.swift || { print -r -- "FAIL undo offers do not use the toast"; fail=1 }
grep -q 'struct UndoBar' Backroom/Views/History/HistoryPieces.swift && { print -r -- "FAIL the old bottom undo bar is still there"; fail=1 }
exit $fail
