#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
h=$app/Backend/History
c=$app/Core/History
views=$app/Views/History
radio=$app/Views/Stats/RadioView.swift
fail=0
grep -qE 'HistorySessionPlays *\{ *recentRow\(' $radio || { print -r -- "FAIL History's first page does not list its plays in sessions (HistorySessionPlays)"; fail=1 }
grep -qF 'history.plays.prefix(' $radio && { print -r -- "FAIL History's first page still lists plays one after another outside sessions"; fail=1 }
grep -rqE 'struct (HistorySessionsView|SessionsPinnedHeader|HistoryMonthView|HistoryActivityGraph)\b' $app && { print -r -- "FAIL the separate Sessions screen is still there"; fail=1 }
[[ -f $views/HistoryView.swift || -f $h/SessionListing.swift ]] && { print -r -- "FAIL the old Sessions screen files are still there"; fail=1 }
grep -qF 'LibraryChangesView()' $radio || { print -r -- "FAIL the History top-bar button does not open Library Changes"; fail=1 }
grep -qF 'label: "Library Changes", action: openHistory' $radio || { print -r -- "FAIL the History top-bar button is not called Library Changes"; fail=1 }
grep -qF '.navigationTitle("Library Changes")' $views/LibraryChangesView.swift || { print -r -- "FAIL the inner screen is not Library Changes"; fail=1 }
grep -qF 'HistoryView()' $app/Views/NowPlaying/NowPlayingView.swift && { print -r -- "FAIL Now Playing still opens the old Sessions screen"; fail=1 }
plays=$views/HistorySessionPlays.swift
grep -qF 'folds.isOpen(' $plays || { print -r -- "FAIL sessions do not open and close by SessionFolds"; fail=1 }
grep -qF 'await plays.sessions(key)' $plays || { print -r -- "FAIL the session list does not ask PlayHistory.sessions"; fail=1 }
grep -qF 'PlaySessions.listing(' $h/PlayHistory.swift || { print -r -- "FAIL sessions are not grouped by PlaySessions"; fail=1 }
grep -qF 'places: mod.sessionPlaces' $plays || { print -r -- "FAIL session names ignore the place switch"; fail=1 }
grep -qE '@State private var graphShown = false$' $radio || { print -r -- "FAIL the Stats chart is not hidden until asked for (graphShown starts false)"; fail=1 }
grep -qF 'TopBarButton(systemName: "chart.bar", label: graphShown ? "Hide Chart" : "Show Chart", action: toggleGraph)' $radio || { print -r -- "FAIL Stats has no chart button in the top bar to show and hide the chart"; fail=1 }
[[ $(grep -c 'StatsGraphView(' $radio) -eq $(grep -A1 -E 'if graphShown \{' $radio | grep -c 'StatsGraphView(') ]] || { print -r -- "FAIL a Stats chart shows without the chart button (every StatsGraphView sits right under if graphShown {)"; fail=1 }
grep -qF 'onHold:' $radio || { print -r -- "FAIL holding the Stats graph does not move History"; fail=1 }
grep -qF 'PlaySessions.jump(' $plays || { print -r -- "FAIL History does not jump to the held day's session"; fail=1 }
grep -qF 'proxy.scrollTo(' $plays || { print -r -- "FAIL History does not scroll to the held day"; fail=1 }
grep -qF 'ArtworkView(url:' $plays || { print -r -- "FAIL session rows lost their cover"; fail=1 }
grep -qF 'HistoryText.day(' $plays || { print -r -- "FAIL sessions are not under day headings"; fail=1 }
filters=$views/SessionsHeader.swift
grep -qF 'PickListPopover(' $filters || { print -r -- "FAIL All Artists does not open the shared arrow popover (PickListPopover)"; fail=1 }
grep -qF 'ArtistPhotoView(name:' $filters || { print -r -- "FAIL the artist picker shows no artist photos"; fail=1 }
grep -qF 'Picker("Artist"' $filters && { print -r -- "FAIL All Artists is still a plain menu"; fail=1 }
grep -qF 'spacing: Design.Stats.historyRowGap' $plays || { print -r -- "FAIL the gap under History's filter row is not Design.Stats.historyRowGap"; fail=1 }
grep -qF 'spacing: Design.Stats.historyRowGap' $radio || { print -r -- "FAIL the gap above History's filter row is not Design.Stats.historyRowGap"; fail=1 }
grep -qE 'static let historyRowGap: CGFloat = 11$' $app/Core/Shared/Design.swift || { print -r -- "FAIL the gap between History's rows is not half the page's 22-point gap"; fail=1 }
[[ -f $c/PlaySessions.swift ]] || { print -r -- "FAIL there is no Foundation-only session rule at Core/History/PlaySessions.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $c/PlaySessions.swift | grep -q '^import ' && { print -r -- "FAIL PlaySessions.swift imports more than Foundation"; fail=1 }
exit $fail
