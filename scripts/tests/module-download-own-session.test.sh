#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
registry=$probe_root/Backroom/Backend/Modules/ModuleRegistry.swift
fail=0
review=$(awk '/    func review\(from given: URL\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $registry)
[[ -n $review ]] || { print -r -- "FAIL review(from:) not found in $registry"; exit 1 }
if print -r -- "$review" | grep -q 'URLSession.shared'; then
  print -r -- "FAIL module code is downloaded through URLSession.shared: it shares the app's cookies and cache, so an old cached copy of a module can be installed; use ModuleRegistry.scriptSession"
  fail=1
fi
print -r -- "$review" | grep -q 'Self.scriptSession' || { print -r -- "FAIL module code is not downloaded through ModuleRegistry.scriptSession"; fail=1 }
print -r -- "$review" | grep -q 'ModuleMoves.longestScript' || { print -r -- "FAIL a module file of any size is read into memory and run: refuse one over ModuleMoves.longestScript"; fail=1 }
session=$(awk '/static let scriptSession/ { on = 1 } on { print } on && /^    }\(\)$/ { exit }' $registry)
for want in 'URLSessionConfiguration.ephemeral' 'urlCache = nil' 'httpCookieStorage = nil' 'reloadIgnoringLocalAndRemoteCacheData'; do
  print -r -- "$session" | grep -qF "$want" || { print -r -- "FAIL scriptSession lacks $want"; fail=1 }
done
exit $fail
