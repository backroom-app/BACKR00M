#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/search-keeps-top-bar
fail=0
out=$(scripts/search-keeps-top-bar.sh $dir/good 2>&1) || { print -r -- "a kept top bar was flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/search-keeps-top-bar.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "a top bar that fades away from its search field passed the guard"; fail=1; fi
print -r -- "$out" | grep -q "Alone.swift" || { print -r -- "guard missed Alone.swift"; fail=1 }
out=$(scripts/search-keeps-top-bar.sh 2>&1) || { print -r -- "the app leaves a search field alone when its top bar hides:"; print -r -- "$out"; fail=1 }
exit $fail
