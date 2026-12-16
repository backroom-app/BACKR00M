#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
registry=$probe_root/Backroom/Backend/Modules/ModuleRegistry.swift
fail=0
warm=$(awk '/    func warmUp\(\) \{/ { on = 1 } on { print } on && /^    }$/ { exit }' $registry)
[[ -n $warm ]] || { print -r -- "FAIL warmUp not found in $registry"; exit 1 }
mark=$(print -r -- "$warm" | grep -n 'markLoading(record.moduleID)' | head -1 | cut -d: -f1)
prep=$(print -r -- "$warm" | grep -n 'engine.prepare(script: script' | head -1 | cut -d: -f1)
clear=$(print -r -- "$warm" | grep -n 'loaded(record.moduleID)' | head -1 | cut -d: -f1)
skip=$(print -r -- "$warm" | grep -n 'frozeLoading(record.moduleID)' | head -1 | cut -d: -f1)
if [[ -z $mark || -z $prep || -z $clear ]] || (( mark > prep || clear < prep )); then
  print -r -- "FAIL a module whose script never finishes loading (while(true){}) hangs Backroom at every launch: mark it before engine.prepare and clear the mark after"
  fail=1
fi
if [[ -z $skip || -z $prep ]] || (( skip > prep )); then
  print -r -- "FAIL a module that froze the last launch is loaded again: skip it (frozeLoading) before engine.prepare, so Settings can be reached to remove it"
  fail=1
fi
print -r -- "$warm" | grep -q 'ModuleLoadMark.froze' || { print -r -- "FAIL the skipped module does not say why (ModuleLoadMark.froze)"; fail=1 }
remove=$(awk '/    func uninstall\(moduleID: String\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $registry)
print -r -- "$remove" | grep -q 'loaded(' || { print -r -- "FAIL removing a module keeps its freeze mark, so adding it again is refused forever"; fail=1 }
save=$(awk '/private func saveScript\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $registry)
print -r -- "$save" | grep -q 'loaded(' || { print -r -- "FAIL adding a module again keeps its freeze mark"; fail=1 }
exit $fail
