#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
export PRIVATE_SYMBOL_EXPORTS=$PWD/scripts/tests/private-symbols/exports.txt
fail=0
out=$(scripts/private-symbols.sh 2>&1) || { print -r -- "FAIL: the app's hidden names are not all found in the export list: $out"; fail=1 }
[[ $out == *"names checked against $PRIVATE_SYMBOL_EXPORTS"* ]] || { print -r -- "FAIL: the check does not say where it read the names: $out"; fail=1 }
print -r -- 'let zz = privateSymbol("_UIMadeUpNameForTheTest")' > $probe_root/Backroom/Views/ZZPrivateProbe.swift
out=$(AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh 2>&1) && { print -r -- "FAIL: a made-up hidden name passed"; fail=1 }
[[ $out == *'"_UIMadeUpNameForTheTest"'* ]] || { print -r -- "FAIL: the made-up name is not named: $out"; fail=1 }
out=$(AMR_GUARD_ROOT=$probe_root PRIVATE_SYMBOL_TABLE=$PWD/scripts/tests/private-symbols/table.tsv scripts/private-symbols.sh 2>&1)
[[ $out == *"UIKitCore has it only as a local symbol"* ]] || { print -r -- "FAIL: a name only local in UIKitCore is not called local: $out"; fail=1 }
[[ $out == *"near miss: MediaCoreUI undefined __UIMadeUpNameForTheTestV2 from UIKitCore"* ]] || { print -r -- "FAIL: a similar imported name and its library are not shown: $out"; fail=1 }
print -r -- 'let zz = dlsym(nil, "x")' > $probe_root/Backroom/Views/ZZPrivateProbe.swift
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 && { print "FAIL: a raw dlsym passed"; fail=1 }
print -r -- 'let zz = privateSymbol(name)' > $probe_root/Backroom/Views/ZZPrivateProbe.swift
AMR_GUARD_ROOT=$probe_root scripts/private-symbols.sh >/dev/null 2>&1 && { print "FAIL: a name that is not written out passed"; fail=1 }
[[ $fail -eq 0 ]] && print "private-symbols: ok"
exit $fail
