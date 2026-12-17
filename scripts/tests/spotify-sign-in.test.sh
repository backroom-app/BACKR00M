#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
sheet=$app/Views/Settings/ExportifyImportView.swift
hook=$app/Backend/Import/WebSessionImport/YouTubeMusicSession.swift
read=$app/Backend/Import/WebSessionImport/ImportModuleRead.swift
registry=$app/Backend/Modules/ModuleRegistry.swift
sites=$app/Core/Import/LibraryImportFile.swift
screen=$app/Views/Settings/ImportLibraryView.swift
signin=$app/Core/Import/WebSignIn.swift
rules=$app/Core/Import/ModuleSignIn.swift
module=modules/import/modules/import.js
[[ -f $signin ]] || { print -r -- "FAIL there is no WebSignIn in Core/Import: which sign-in pages cannot finish inside the app (Google, Facebook, a jump to another app) and what the sheet says then is decided in Core"; fail=1 }
[[ -f $rules ]] || { print -r -- "FAIL there is no ModuleSignIn in Core/Import: which sign-in page a module may open, where its answer is caught and where the code is traded are checked in Core (owner, Dec 16: Spotify's sign-in lives in a module, so it is fixed without an app update)"; fail=1 }
grep -rqF '9950ac751e34487dbbe027c4fd7f8e99' $app && { print -r -- "FAIL the app holds Exportify's Spotify app key; the import module names it, so a change at Exportify or Spotify is fixed in the module"; fail=1 }
grep -qF 'signIn: signIn,' $module || { print -r -- "FAIL the import module does not say where to sign in to Spotify"; fail=1 }
grep -qF 'method: "signIn"' $registry || { print -r -- "FAIL Backroom does not ask the import module where to sign in"; fail=1 }
grep -qF 'ImportModuleRead.signIn(service: "spotify")' $sheet || { print -r -- "FAIL the sheet does not take Spotify's sign-in from the import module"; fail=1 }
grep -qF 'ModuleSignIn.callback(' $sheet || { print -r -- "FAIL the sheet does not catch the sign-in's answer before its page (Exportify's) loads"; fail=1 }
grep -qF 'ModuleSignIn.shows(' $sheet || { print -r -- "FAIL the sign-in page is shown on any host, not only the sign-in pages the module names"; fail=1 }
grep -qF 'showsPage ? .infinity : 0' $sheet || { print -r -- "FAIL the web view is not kept out of sight behind Backroom's own screen while it is on no sign-in page"; fail=1 }
grep -qF 'ImportModuleRead.token(code: code, attempt: attempt)' $sheet || { print -r -- "FAIL the sheet does not trade the code for a token itself"; fail=1 }
grep -qF 'guard let (data, response) = try? await URLSession.shared.data(for: request),' $read || { print -r -- "FAIL Backroom does not make the code trade itself"; fail=1 }
grep -qF 'Use Exportify' $screen && { print -r -- "FAIL Spotify still has two options (owner, Dec 16: remove the duplicate, one Spotify option)"; fail=1 }
grep -qF 'fallbackSite' $sites && { print -r -- "FAIL Spotify still names Exportify's page as a second way in"; fail=1 }
grep -qF 'case exportify' $sites && { print -r -- "FAIL Exportify's own page is still a site the app can open"; fail=1 }
grep -qE 'case \.spotify, \.tidal:' $hook && { print -r -- "FAIL the token catcher still runs on Spotify's pages; Spotify's token comes from the module's sign-in"; fail=1 }
grep -qF 'site.before' $sheet || { print -r -- "FAIL the sheet does not say in one line what will happen before the sign-in page opens (WebImportSite.before)"; fail=1 }
grep -qF 'WebSignIn.stop(at:' $sheet || { print -r -- "FAIL a sign-in page that cannot finish in the app (Google, Facebook, a jump to the Spotify app) leaves a dead page instead of saying so"; fail=1 }
grep -qF 'didFailProvisionalNavigation' $sheet || { print -r -- "FAIL a page that fails to load leaves a blank sheet instead of saying so"; fail=1 }
grep -qF 'func showFound(' $sheet || { print -r -- "FAIL after sign-in the sheet imports at once instead of showing the playlists it found"; fail=1 }
exit $fail
