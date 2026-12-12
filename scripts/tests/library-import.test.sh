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
icons=$app/Backend/Import/ImportAppIcons.swift
grep -nE 'row\[|as\? (Int|Double|String)' $icons && { print -r -- "FAIL ImportAppIcons reads Apple's rows by hand: the service icons go through ITunesProvider.appIcon, which uses the shared row readers"; fail=1 }
grep -qF 'ITunesProvider.appIcon(' $icons || { print -r -- "FAIL ImportAppIcons does not read the service icons through ITunesProvider.appIcon"; fail=1 }
reader=$(awk '/static func appIcon\(/ {on=1} on {print} on && /^    }/ {exit}' $app/Backend/Search/CatalogProviders.swift)
[[ $reader == *'CatalogRow.appIcon(entry)'* ]] || { print -r -- "FAIL an app icon's number and art are picked by CatalogRow.appIcon (Core; a number sent as text, an empty 512 icon falling back to the 100 one)"; fail=1 }
grep -qF 'func string(_ key: String) -> String? { CatalogRow.text(self, key) }' $app/Backend/Search/CatalogProviders.swift && grep -qF 'func int(_ key: String) -> Int? { CatalogRow.number(self, key) }' $app/Backend/Search/CatalogProviders.swift || { print -r -- "FAIL the catalog's row readers are CatalogRow's (Core), so every row is read one way"; fail=1 }
exit $fail
