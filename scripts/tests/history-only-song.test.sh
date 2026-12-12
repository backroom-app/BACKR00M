#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
twin=$(awk '/static func matches\(_ wanted: Song/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $app/Core/Search/CatalogIdentity.swift)
print -r -- "$twin" | grep -qF 'sameSong(wanted' || { print -r -- "FAIL a song whose file is gone is matched to something other than the same song"; fail=1 }
print -r -- "$twin" | grep -qF 'name(songs[$0].album ?? "") == album' || { print -r -- "FAIL a song whose file is gone can play the same song from another release"; fail=1 }
grep -qF 'Self.libraryTwin(for: track, in: state.albumIDs.compactMap { state.albums[$0] }.flatMap(\.tracks))' $app/Backend/Playback/PlaybackCoordinator.swift || { print -r -- "FAIL a missing file is no longer looked up through LibraryTwin.matches"; fail=1 }
menu=$(awk '/private func trackDotsMenu/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $app/Views/Stats/RadioView.swift)
print -r -- "$menu" | grep -q 'localAlbum(titled:' && { print -r -- "FAIL Stats links a played song to a library album by its album name alone, so a song with no file shows as a library album"; fail=1 }
grep -qF 'guard HistoryStore.isAvailable(track) else { return nil }' $app/Views/Stats/RadioView.swift || { print -r -- "FAIL Stats offers Go to Album for a song whose file is gone"; fail=1 }
zsh scripts/tests/library-twin.test.sh >/dev/null || { print -r -- "FAIL the twin rules (scripts/tests/library-twin.test.sh) fail"; fail=1 }
[[ $fail -eq 0 ]] && print "history-only songs: ok"
exit $fail
