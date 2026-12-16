#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
view=$probe_root/Backroom/Views/Create/CreateView.swift
fail=0
uses=$(grep -n 'Self\.pseudo' $view | grep -v 'pseudoEmail\|pseudoPassword')
[[ -n $uses ]] || { print -r -- "FAIL the Debug sign-in shortcut is not found in $view"; exit 1 }
bad=$(print -r -- "$uses" | grep -v 'Self.pseudoFor(address)')
if [[ -n $bad ]]; then
  print -r -- "FAIL Debug builds sign any typed email in with the one fixed password from the repo, on the live project (someone with a Debug build can take over or pre-register a real person's account): the shortcut is only for @backroom.test addresses (Self.pseudoFor(address))"
  print -r -- "$bad"; fail=1
fi
rule=$(awk '/static func pseudoFor\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $view)
print -r -- "$rule" | grep -q 'hasSuffix("@backroom.test")' || { print -r -- "FAIL pseudoFor does not keep the shortcut to @backroom.test addresses"; fail=1 }
print -r -- "$rule" | grep -q 'pseudo &&' || { print -r -- "FAIL pseudoFor is on outside Debug"; fail=1 }
exit $fail
