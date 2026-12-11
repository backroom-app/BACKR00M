#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
engine=$app/Backend/Modules/ModuleEngine.swift
registry=$app/Backend/Modules/ModuleRegistry.swift
fail=0
grep -q 'moduleID + "\." + key' $engine && { echo "FAIL a module's saved settings are named by its id and the key alone"; fail=1 }
grep -rq 'settingValue(moduleID:' Backroom && { echo "FAIL settings are still read or written by module id alone"; fail=1 }
grep -q 'ModuleOrigin\.setting(' $engine || { echo "FAIL module settings are named by ModuleOrigin.setting"; fail=1 }
awk '/func activate\(/,/^    }$/' $engine | grep -q 'forgetSettings(' || { echo "FAIL a module from another address that takes over an id starts without the old module's settings"; fail=1 }
awk '/func remove\(moduleID:/,/^    }$/' $engine | grep -q 'forgetSettings(' || { echo "FAIL removing a module deletes its saved settings"; fail=1 }
grep -q 'adoptLegacySettings(' $registry || { echo "FAIL settings saved before the change are carried over once at load"; fail=1 }
exit $fail
