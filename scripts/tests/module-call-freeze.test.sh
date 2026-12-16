#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
engine=$probe_root/Backroom/Backend/Modules/ModuleEngine.swift
registry=$probe_root/Backroom/Backend/Modules/ModuleRegistry.swift
fail=0
body=$(awk '/    private func awaitJS\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $engine)
[[ -n $body ]] || { print -r -- "FAIL awaitJS not found in $engine"; exit 1 }
mark=$(print -r -- "$body" | grep -n 'ModuleLoadMark.mark(' | head -1 | cut -d: -f1)
run=$(print -r -- "$body" | grep -n 'method.call(withArguments: args)' | head -1 | cut -d: -f1)
clear=$(print -r -- "$body" | grep -n 'ModuleLoadMark.clear(' | head -1 | cut -d: -f1)
if [[ -z $mark || -z $run || -z $clear ]] || (( mark > run || clear < run )); then
  print -r -- "FAIL a module call that never returns (a loop in searchTracks) freezes Backroom on every search after each launch: mark the module before its code runs and clear the mark after, so the next launch skips it"
  fail=1
fi
grep -q 'ModuleLoadMark.froze(' $registry || { print -r -- "FAIL the registry does not read the shared mark (ModuleLoadMark.froze)"; fail=1 }
exit $fail
