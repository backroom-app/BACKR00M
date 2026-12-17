#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
sheet=$app/Views/Settings/ExportifyImportView.swift
hook=$app/Backend/Import/WebSessionImport/YouTubeMusicSession.swift
session=$app/Backend/Import/WebSessionImport/SpotifySession.swift
sites=$app/Core/Import/LibraryImportFile.swift
signin=$app/Core/Import/WebSignIn.swift
pkce=$app/Core/Import/WebSession/SpotifySignIn.swift
[[ -f $signin ]] || { print -r -- "FAIL there is no WebSignIn in Core/Import: which sign-in pages cannot finish inside the app (Google, Facebook, a jump to another app) and what the sheet says then is decided in Core"; fail=1 }
[[ -f $pkce ]] || { print -r -- "FAIL there is no SpotifySignIn in Core/Import/WebSession: Import from Spotify opens Exportify's own page, a duplicate of Use Exportify (owner, Dec 16: the user never deals with the Exportify website); Backroom opens Spotify's own sign-in and takes the code itself"; fail=1 }
grep -qF 'case .spotify: URL(string: "https://exportify.app")!' $sites && { print -r -- "FAIL Import from Spotify still opens exportify.app, so the user sees Exportify's page"; fail=1 }
grep -qF 'SpotifySignIn.callback(' $sheet || { print -r -- "FAIL the sheet does not catch Spotify's answer before it reaches Exportify's page, so Exportify's page loads after sign-in"; fail=1 }
grep -qF 'attempt.address' $sheet || { print -r -- "FAIL the sheet does not open Spotify's own sign-in page (SpotifySignIn.Attempt.address)"; fail=1 }
grep -qF 'SpotifySession.token(' $sheet || { print -r -- "FAIL the sheet does not trade Spotify's code for a token itself"; fail=1 }
grep -qF 'signedIn' $sheet || { print -r -- "FAIL after sign-in the web page stays on screen instead of Backroom's own screen"; fail=1 }
grep -qF 'SpotifySignIn.tokenAddress' $session || { print -r -- "FAIL SpotifySession does not trade the code at Spotify's token address"; fail=1 }
grep -qE 'case \.spotify, \.tidal:' $hook && { print -r -- "FAIL the token catcher still runs on Spotify's pages; Spotify's token now comes from Backroom's own sign-in"; fail=1 }
grep -qF 'site.before' $sheet || { print -r -- "FAIL the sheet does not say in one line what will happen before the sign-in page opens (WebImportSite.before)"; fail=1 }
grep -qF 'WebSignIn.stop(at:' $sheet || { print -r -- "FAIL a sign-in page that cannot finish in the app (Google, Facebook, a jump to the Spotify app) leaves a dead page instead of saying so"; fail=1 }
grep -qF 'didFailProvisionalNavigation' $sheet || { print -r -- "FAIL a page that fails to load leaves a blank sheet instead of saying so"; fail=1 }
grep -qF 'func showFound(' $sheet || { print -r -- "FAIL after sign-in the sheet imports at once instead of showing the playlists it found"; fail=1 }
exit $fail
