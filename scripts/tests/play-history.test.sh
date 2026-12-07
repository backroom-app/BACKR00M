#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
store=$app/Backend/Library/PlayHistoryStore.swift
rules=$app/Backend/Library/PlayHistoryList.swift
body() {
  awk -v name="$1" '
    $0 ~ "^    (private )?(func )?" name { copying = 1 }
    copying { print }
    copying && /^    }$/ { exit }
  ' $2
}
built=$(body 'init\(file:' $store)
[[ -n $built ]] || { print -r -- "FAIL PlayHistoryStore has no init(file:settings:)"; fail=1 }
print -r -- "$built" | grep -qF 'file.value' && { print -r -- "FAIL PlayHistoryStore reads and decodes the saved history on the main thread while it is built"; fail=1 }
print -r -- "$built" | grep -qF 'Work.background' || { print -r -- "FAIL PlayHistoryStore does not load the saved history in the background"; fail=1 }
saves=$(grep -c 'file\.save(' $store)
landed=$(body 'landed\(' $store | grep -c 'file\.save(')
guarded=$(grep -cE 'if list\.isLoaded \{ file\.save\(' $store)
(( saves == landed + guarded )) || { print -r -- "FAIL PlayHistoryStore can save before the saved history has loaded (a save then would replace the whole history)"; fail=1 }
(( landed >= 1 )) || { print -r -- "FAIL PlayHistoryStore does not save plays held during the load once it lands"; fail=1 }
grep -qF 'list.apply(' $store || { print -r -- "FAIL PlayHistoryStore does not send plays and removals through PlayHistoryList"; fail=1 }
grep -qF 'list.land(' $store || { print -r -- "FAIL PlayHistoryStore does not replay held plays onto the loaded history"; fail=1 }
grep -qF 'await history.loaded()' $app/Views/Stats/RadioView.swift || { print -r -- "FAIL Stats tallies before the saved history has loaded"; fail=1 }
grep -qF 'PlayHistoryStore.shared.landing' $app/Views/Library/LibraryListsView.swift || { print -r -- "FAIL the Most Listened sort does not redo itself when the saved history lands"; fail=1 }
nowplaying=$(awk '/^struct NowPlayingScreen: View \{$/ { on = 1 } on { print } on && /^}$/ { exit }' $app/Views/NowPlaying/NativeNowPlaying.swift)
print -r -- "$nowplaying" | grep -qF 'history: PlayHistoryStore.shared.entries' || { print -r -- "FAIL Now Playing no longer takes its history from PlayHistoryStore"; fail=1 }
print -r -- "$nowplaying" | grep -qE '@ObservedObject private var [A-Za-z]+ = PlayHistoryStore\.shared\.landing' || { print -r -- "FAIL Now Playing keeps an empty history when it is drawn before the saved history lands"; fail=1 }
[[ -f $rules ]] || { print -r -- "FAIL no Foundation-only play history rules at Backend/Library/PlayHistoryList.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $rules | grep -q '^import ' && { print -r -- "FAIL PlayHistoryList.swift imports more than Foundation"; fail=1 }
out=$tmpdir/play-history-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Models/MusicModels.swift" "$rules" scripts/tests/play-history/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the play history test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
