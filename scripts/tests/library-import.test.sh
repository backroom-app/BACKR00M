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
[[ $reader == *'entry.int("trackId")'* ]] || { print -r -- "FAIL an app's number is read with the shared int reader (it also takes a number sent as text)"; fail=1 }
[[ $reader == *'entry.string("artworkUrl512") ?? entry.string("artworkUrl100")'* ]] || { print -r -- "FAIL an app icon falls back to the 100-pixel art when the 512 one is missing or empty (shared string reader)"; fail=1 }
exit $fail
