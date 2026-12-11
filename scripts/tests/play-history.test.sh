#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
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
recording=$(body 'recordListen\(' $app/Backend/Playback/PlaybackCoordinator.swift)
print -r -- "$recording" | grep -qF 'listen.take()' || { print -r -- "FAIL a play is kept only past the old listen threshold, so short plays never reach History"; fail=1 }
print -r -- "$recording" | grep -qF 'counted: PlayCount.counts(heard)' || { print -r -- "FAIL plays are not saved with whether they counted (PlayCount.counts)"; fail=1 }
grep -q 'PlaybackRules' $app/Backend/Playback/ListenClock.swift && { print -r -- "FAIL ListenClock still decides what counts by the Last.fm threshold"; fail=1 }
published=$(body 'publish\(' $store)
print -r -- "$published" | grep -qF 'PlayHistoryList.counted(' || { print -r -- "FAIL Stats totals, charts and Now Playing's history take plays that did not count"; fail=1 }
print -r -- "$published" | grep -qE '^ +plays = ' || { print -r -- "FAIL History has no list of every play"; fail=1 }
tally=$(awk '/static func tally\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $store)
print -r -- "$tally" | grep -qF 'PlayHistoryList.counted(entries)' || { print -r -- "FAIL the totals can count plays under 10 seconds"; fail=1 }
radio=$app/Views/Stats/RadioView.swift
grep -qF 'history.plays' $radio || { print -r -- "FAIL the History page does not list every play"; fail=1 }
grep -qE 'if !entry\.isCounted \{ NotCountedMark\(\) \}' $radio || { print -r -- "FAIL plays under 10 seconds are not marked as not counted in History"; fail=1 }
grep -qF 'accessibilityLabel(' $app/Views/Shared/StatsLook.swift || { print -r -- "FAIL the not-counted mark has no spoken label"; fail=1 }
mark=$(awk '/^struct NotCountedMark: View \{$/ { on = 1 } on { print } on && /^}$/ { exit }' $app/Views/Shared/StatsLook.swift)
print -r -- "$mark" | grep -qF '.imageScale(.small)' || { print -r -- "FAIL the not-counted mark is not drawn small (.imageScale(.small))"; fail=1 }
print -r -- "$mark" | grep -qF '.foregroundStyle(Palette.secondaryText)' || { print -r -- "FAIL the not-counted mark is not gray (Palette.secondaryText)"; fail=1 }
grep -rnE 'heard *[<>]=? *[0-9]|[0-9]+ *[<>]=? *[A-Za-z.]*heard\b' $app/Views/History $app/Views/Stats $app/Backend/History && { print -r -- "FAIL History marks short plays with its own seconds rule instead of PlayCount.counts"; fail=1 }
grep -qF 'PlayCount.counts($0.heard)' $app/Views/History/SessionDetailView.swift || { print -r -- "FAIL the session page marks skipped plays by another rule than PlayCount"; fail=1 }
grep -qF 'appTab("History", icon:' $app/App/ContentView.swift || { print -r -- "FAIL the tab is not called History"; fail=1 }
grep -qE 'case \.overview: "History"' $radio || { print -r -- "FAIL the History page's title is not History"; fail=1 }
grep -qF '"Stats"' $radio $app/App/ContentView.swift $app/Views/Onboarding/Tour.swift && { print -r -- "FAIL the History page is still called Stats somewhere"; fail=1 }
grep -qF 'title: "History"' $app/Views/Onboarding/Tour.swift || { print -r -- "FAIL the tour still names the page Stats"; fail=1 }
grep -qF 'label: "Sessions", action: openHistory' $radio || { print -r -- "FAIL the top-bar button still opens History inside History"; fail=1 }
grep -qF '.navigationTitle("Sessions")' $app/Views/History/HistoryView.swift || { print -r -- "FAIL the screen with sessions and library changes is not called Sessions"; fail=1 }
[[ -f $rules ]] || { print -r -- "FAIL no Foundation-only play history rules at Backend/Library/PlayHistoryList.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $rules | grep -q '^import ' && { print -r -- "FAIL PlayHistoryList.swift imports more than Foundation"; fail=1 }
out=$tmpdir/play-history-test
if ! swiftc -swift-version 6 -o "$out" "$app/Backend/Models/MusicModels.swift" "$rules" "$app/Backend/Playback/ListenClock.swift" scripts/tests/play-history/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the play history test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
