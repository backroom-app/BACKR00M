#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./amr-env-debug-only.sh "$PWD/tests/amr-env-debug-only/good" 2>&1) || { print -r -- "flag file inside #if DEBUG was flagged:"; print -r -- "$out"; fail=1 }
out=$(./amr-env-debug-only.sh "$PWD/tests/amr-env-debug-only/bad" 2>&1)
[[ $? -ne 0 && $out == *Hook.swift* ]] || { print -r -- "flag file read outside #if DEBUG was not caught"; fail=1 }
[[ $out == *Argument.swift* ]] || { print -r -- "a -amr launch argument read outside #if DEBUG was not caught"; fail=1 }
[[ $out == *Screen.swift* ]] || { print -r -- "FAIL: a -AMR-screen launch argument read outside #if DEBUG was not caught"; fail=1 }
[[ -f $PWD/tests/amr-env-debug-only/good/Screen.swift ]] || { print -r -- "FAIL: no good fixture reads -AMR-screen inside #if DEBUG"; fail=1 }
out=$(./amr-env-debug-only.sh "$PWD/tests/amr-env-debug-only/missing" 2>&1)
[[ $? -ne 0 ]] || { print -r -- "FAIL: a folder that does not exist passed as ok: $out"; fail=1 }
exit $fail
