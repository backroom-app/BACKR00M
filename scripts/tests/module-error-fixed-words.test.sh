#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
engine=$probe_root/Backroom/Backend/Modules/ModuleEngine.swift
registry=$probe_root/Backroom/Backend/Modules/ModuleRegistry.swift
fail=0
words=$(awk '/^enum ModuleError/ { on = 1 } on { print } on && /^}$/ { exit }' $engine)
[[ -n $words ]] || { print -r -- "FAIL enum ModuleError not found in $engine"; exit 1 }
if print -r -- "$words" | grep -E 'case \.(callFailed|threw|scriptBroken)\(let [a-z]+\): .*\\\(' >/dev/null; then
  print -r -- "FAIL a module's own error text is shown to the listener (a module can throw \"Signed out, sign in at ...\"): show fixed words"
  fail=1
fi
print -r -- "$words" | grep -q 'case threw' || { print -r -- "FAIL ModuleError has no threw case for what a module throws"; fail=1 }
print -r -- "$words" | grep -q 'var detail' || { print -r -- "FAIL ModuleError keeps no detail for the private log"; fail=1 }
hits=$(grep -nE '(loadFailed|callFailed)\((namespace\.lastException|thrown|error\.toString)' $engine)
[[ -z $hits ]] || { print -r -- "FAIL module text is put into a shown error:"; print -r -- "$hits"; fail=1 }
hits=$(grep -nE 'ModuleError\.[a-zA-Z]+\(".*\\\((name|module\.info\.name|moduleID)\)' $engine $registry)
[[ -z $hits ]] || { print -r -- "FAIL a module's raw name or id is put into a shown error (use ModuleReview.shownName):"; print -r -- "$hits"; fail=1 }
exit $fail
