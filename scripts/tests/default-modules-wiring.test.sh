#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
registry=$app/Backend/Modules/ModuleRegistry.swift
fail=0
need() {
  grep -qF -- "$1" $registry || { print -r -- "FAIL: $2"; fail=1 }
}
need 'guard DefaultModules.comeWithTheApp else { return }' "Release builds come with no modules: only Debug installs the defaults by itself (owner, Dec 16: modules are on GitHub only)"
need 'DefaultModules.Record(read: FileDefaults.shared.stringArray(forKey:),' "ModuleRegistry hands DefaultModules the saved settings reader itself, so a missing record stays missing (review c, guards-6)"
need 'write: { FileDefaults.shared.set($0, forKey: $1) })' "ModuleRegistry's record writes where it reads, under the key DefaultModules names"
need 'DefaultModules.start(installed: installed, hasModuleList: hasModuleList,' "ModuleRegistry passes its installed ids and whether it had a module list to DefaultModules.start, which saves what was offered (review N3)"
need 'await DefaultModules.install(install, record: record) { (try? await self.addModule(urlString: $0.url, automatic: true)) != nil }' "each planned default goes through DefaultModules.install, which records only the ones that installed (review N3)"
grep -nE 'AMRDefaultModulesOffered|offeredKey *=|\?\? \[\]' $registry | grep -n 'ffered' && { print -r -- "FAIL: ModuleRegistry names or fills in the offered record itself: DefaultModules keeps the key and reads it"; fail=1 }
(( fail )) || print "ok   default modules read and save their record only through DefaultModules"
exit $fail
