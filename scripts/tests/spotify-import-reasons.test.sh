#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
core=$app/Core/Import/SpotifyImportProblem.swift
sheet=$app/Views/Settings/ExportifyImportView.swift
page=$app/Views/Settings/ImportLibraryView.swift
session=$app/Backend/Import/WebSessionImport/SpotifySession.swift
client=$app/Backend/Search/SpotifyClient.swift
[[ -f $core ]] || { print -r -- "FAIL there is no SpotifyImportProblem in Core/Import: why a Spotify import failed, and what to do instead, is decided in Core"; fail=1 }
grep -qF 'try the export file instead' $sheet && { print -r -- "FAIL a failed sign-in read tells every service to try the export file, but Spotify and YouTube Music have no Choose Export File (owner, Dec 14-15)"; fail=1 }
grep -qF 'site.readFailed' $sheet || { print -r -- "FAIL a failed sign-in read does not say what this service offers instead (WebImportSite.readFailed)"; fail=1 }
grep -qF '429' $session || { print -r -- "FAIL Spotify's sign-in read skips playlists silently when Spotify says to slow down (429): it waits Spotify's Retry-After or says why it stopped"; fail=1 }
grep -qF 'Work.pause(' $session || { print -r -- "FAIL Spotify's sign-in read does not wait out a 429 through Work.pause"; fail=1 }
grep -qF 'SpotifyImportProblem.noAppKey' $page || { print -r -- "FAIL Paste Playlist Link without a Spotify app key says only \"Add a Spotify Client ID and Secret in Settings\": it should say the link needs one and name the ways that don't"; fail=1 }
grep -qF 'LibraryImportFile.spotifyLinkProblem(' $page || { print -r -- "FAIL a pasted short spotify.link or an album or song link only says \"Copy a Spotify playlist link first\""; fail=1 }
playlist=$(awk '/func playlist\(_ id: String\)/ {on=1} on {print} on && /^    }/ {exit}' $client)
first=$(print -r -- $playlist | sed -n '2p')
[[ $first == *'lastError = nil'* || $first == *'lastAnswer = nil'* ]] || { print -r -- "FAIL SpotifyClient.playlist keeps the last error of an earlier Spotify call, so a failed link can show an old, unrelated reason"; fail=1 }
failed=$(awk '/func playlistFailed\(\)/ {on=1} on {print} on && /^    }/ {exit}' $client)
[[ $playlist == *'playlistFailed()'* && $failed == *'SpotifyImportProblem.of('* ]] || { print -r -- "FAIL a playlist Spotify refuses (404 for its own mixes or a private playlist) says only \"Spotify returned HTTP 404\""; fail=1 }
grep -qF 'checkingToken' $sheet || { print -r -- "FAIL a second Spotify token that arrives while the first is checked starts a second read of the whole library at once"; fail=1 }
exit $fail
