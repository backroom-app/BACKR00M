#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/menu-repeats-tap
fail=0
out=$(python3 scripts/menu-repeats-tap.py $dir/good 2>&1) || { print -r -- "FAIL a menu item that does something the tap does not was flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 scripts/menu-repeats-tap.py $dir/bad 2>&1)
for f in SessionRow Bubble; do
  [[ $out == *"$f.swift"* ]] || { print -r -- "FAIL a menu item repeating the row's tap got through in $f.swift"; fail=1 }
done
out=$(python3 scripts/menu-repeats-tap.py 2>&1) || { print -r -- "FAIL a context menu in the app repeats what tapping its row does (owner, Dec 14):"; print -r -- "$out"; fail=1 }
exit $fail
