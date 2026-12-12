#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
settings=$app/Views/Settings/BackendSettingsView.swift
grep -qF 'floatingUniversalButton("Import Audio", and: "Import Library"' $settings || { print -r -- "FAIL Settings' Import Audio is not two buttons with Import Library on the right"; fail=1 }
grep -qF 'ImportLibrarySheet()' $app/Views/Library/LibraryView.swift || { print -r -- "FAIL the empty Library does not offer Import Library"; fail=1 }
grep -qF 'ImportLibrarySheet()' $settings || { print -r -- "FAIL Settings' Import Library does not open the import page"; fail=1 }
file=$app/Core/Import/LibraryImportFile.swift
[[ -f $file ]] || { print -r -- "FAIL there is no Foundation-only import reader at Core/Import/LibraryImportFile.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $file | grep -q '^import ' && { print -r -- "FAIL LibraryImportFile.swift imports more than Foundation"; fail=1 }
view=$(awk '/^struct ImportLibraryView/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Settings/ImportLibraryView.swift)
[[ $view == *'.contentMargins(.top, GlassField.inset - GlassField.listFirstBoxTop, for: .scrollContent)'* ]] || { print -r -- "FAIL Import Library keeps the list's built-in gap under its title (owner, Dec 12): trim it like Modules"; fail=1 }
[[ $view == *'.contentMargins(.bottom, 0, for: .scrollContent)'* ]] || { print -r -- "FAIL Import Library keeps the list's built-in gap under its last line (owner, Dec 12)"; fail=1 }
exit $fail
