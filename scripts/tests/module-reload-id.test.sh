#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
registry=$app/Backend/Modules/ModuleRegistry.swift
view=$app/Views/Settings/ModulesView.swift
fail=0
warm=$(awk '/func warmUp\(/,/^    }$/' $registry)
print -r -- "$warm" | grep -q 'engine\.install(' && { echo "FAIL a reloaded module is registered under whatever name its script gives this time"; fail=1 }
print -r -- "$warm" | grep -q 'ModuleMoves\.reloadProblem(saved: record\.moduleID' || { echo "FAIL a reloaded module is checked against the name it was added under"; fail=1 }
print -r -- "$warm" | grep -q 'engine\.discard(' || { echo "FAIL a refused module is stopped"; fail=1 }
print -r -- "$warm" | grep -q 'engine\.activate(' || { echo "FAIL a module that keeps its name is started"; fail=1 }
awk '/func scriptURL\(/,/^    }$/' $registry | grep -q 'ModuleMoves\.isSafeID(' || { echo "FAIL a saved module name that is not a plain file name never names a file"; fail=1 }
uninstall=$(awk '/func uninstall\(/,/^    }$/' $registry)
print -r -- "$uninstall" | grep -q 'removeItem(' || { echo "FAIL removing a module deletes its file"; fail=1 }
print -r -- "$uninstall" | grep -q 'records\.removeAll' || { echo "FAIL removing a module deletes its saved record"; fail=1 }
grep -q 'registry\.uninstall(moduleID: failed\.moduleID)' $view || { echo "FAIL a module that failed to load is removed by the name it was saved under"; fail=1 }
exit $fail
