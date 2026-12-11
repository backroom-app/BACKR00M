#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
dir=scripts/tests/toast-top-bar
app=$PWD/Backroom
toast=$app/Views/Shared/Toast.swift
fail=0
out=$(scripts/toast-top-bar.sh $dir/good 2>&1) || { print -r -- "FAIL a top bar that tells the toast, or a fade outside a top bar, was flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/toast-top-bar.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "FAIL top bars that hide without telling the toast passed the guard"; fail=1; fi
for f in FadingBar FadingGlass; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "FAIL the guard missed $f.swift"; fail=1 }
done
out=$(scripts/toast-top-bar.sh 2>&1) || { print -r -- "FAIL a screen hides its top bar on scroll without moving the toast up:"; print -r -- "$out"; fail=1 }
rule=$app/Views/Shared/ToastTop.swift
[[ -f $rule ]] || { print -r -- "FAIL there is no Foundation-only toast placement rule at $rule"; exit 1 }
grep -vE '^import Foundation$|^$' $rule | grep -q '^import ' && { print -r -- "FAIL ToastTop.swift imports more than Foundation"; fail=1 }
grep -qF 'ToastTop.y(' $toast || { print -r -- "FAIL the toast is not placed by ToastTop.y"; fail=1 }
grep -qF 'Toast.shared.follow()' $toast || { print -r -- "FAIL a shown toast does not follow the top bar when it hides or comes back"; fail=1 }
grep -cE 'ToastPlacement\.barBottom\(\)' $toast | grep -qx 2 || { print -r -- "FAIL the toast's top is worked out somewhere other than ToastPlacement.barBottom (show and follow)"; fail=1 }
grep -rlE 'Toast\.shared\.(top|item)\b' $app --include='*.swift' | grep -vF "$toast" | grep -q . && { print -r -- "FAIL a screen places the toast itself"; fail=1 }
out=$tmpdir/toast-top-test
if ! swiftc -swift-version 6 -o "$out" $rule $dir/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the toast placement test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
