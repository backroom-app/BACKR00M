#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
grep -B1 'Button("Choose Export File")' $app/Views/Settings/ImportLibraryView.swift | grep -q 'if service.readsExportFile' || { print "FAIL Spotify and YouTube Music still offer Choose Export File (owner: sign in, no CSV, no Takeout)"; exit 1 }
print "import-sign-in-only ok"
