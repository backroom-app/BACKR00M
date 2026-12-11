#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
grep -q 'lyrics.offered = raw\["offered"\] as? Bool' Backroom/Backend/Lyrics/LyricsService.swift || { echo "FAIL the app keeps the add-on's thrown-out mark"; fail=1 }
grep -q '\.automaticSynced' Backroom/Backend/Lyrics/LyricsService.swift || { echo "FAIL the synced pick the app makes by itself skips thrown-out sheets"; fail=1 }
exit $fail
