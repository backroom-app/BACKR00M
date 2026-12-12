#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
registry=$app/Backend/Modules/ModuleRegistry.swift
fail=0
need() {
  grep -qF -- "$1" $registry || { print -r -- "FAIL: $2"; fail=1 }
}
need 'stored: FileDefaults.shared.stringArray(forKey:), busy: installingDefaults)' "ModuleRegistry hands DefaultModules.plan the saved settings reader itself, so a missing record stays missing (review c, guards-6)"
need 'FileDefaults.shared.set(plan.offered, forKey: DefaultModules.offeredKey)' "ModuleRegistry saves what the plan says was offered, under DefaultModules.offeredKey"
need 'DefaultModules.offering(module.id, stored: FileDefaults.shared.stringArray(forKey:))' "each installed default is added to the saved record through DefaultModules.offering"
grep -nE 'AMRDefaultModulesOffered|offeredKey *=|\?\? \[\]' $registry | grep -n 'ffered' && { print -r -- "FAIL: ModuleRegistry names or fills in the offered record itself: DefaultModules keeps the key and reads it"; fail=1 }
(( fail )) || print "ok   default modules read and save their record only through DefaultModules"
exit $fail
