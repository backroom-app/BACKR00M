#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
sheet=$app/Views/Settings/ExportifyImportView.swift
hook=$app/Backend/Import/WebSessionImport/YouTubeMusicSession.swift
sites=$app/Core/Import/LibraryImportFile.swift
signin=$app/Core/Import/WebSignIn.swift
[[ -f $signin ]] || { print -r -- "FAIL there is no WebSignIn in Core/Import: which sign-in pages cannot finish inside the app (Google, Facebook, a jump to another app) and what the sheet says then is decided in Core"; fail=1 }
grep -qF 'case .spotify: URL(string: "https://exportify.app")!' $sites || { print -r -- "FAIL Import from Spotify opens open.spotify.com, whose page hands the app no signed-in token on an iPhone (owner, Dec 16: \"it doesn't do shit\"); it opens Spotify's sign-in through Exportify, whose sign-in works in the app"; fail=1 }
grep -qF 'exportify\\.app' $hook || { print -r -- "FAIL the token catcher does not run on exportify.app, so the token Exportify gets from Spotify's sign-in is never read"; fail=1 }
grep -qF 'site.before' $sheet || { print -r -- "FAIL the sheet does not say in one line what will happen before the sign-in page opens (WebImportSite.before)"; fail=1 }
grep -qF 'WebSignIn.stop(at:' $sheet || { print -r -- "FAIL a sign-in page that cannot finish in the app (Google, Facebook, a jump to the Spotify app) leaves a dead page instead of saying so"; fail=1 }
grep -qF 'didFailProvisionalNavigation' $sheet || { print -r -- "FAIL a page that fails to load leaves a blank sheet instead of saying so"; fail=1 }
grep -qF 'func showFound(' $sheet || { print -r -- "FAIL after sign-in the sheet imports at once instead of showing the playlists it found"; fail=1 }
exit $fail
