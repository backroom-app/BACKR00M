#!/bin/zsh
cd "${0:A:h}/../.."
app_root=Backroom
app=$app_root/App/BackroomApp.swift
grep -q 'guard let raw = ProcessInfo.processInfo.environment\["AMR_STALLS"\] else { return }' $app && { print "the freeze watchdog runs only when AMR_STALLS is set"; exit 1 }
sed -n '/^enum HangStack/,/^}/p' $app | grep -q "callStackSymbols" && { print "the hang signal handler builds symbol strings on the frozen thread (it can lock up inside malloc)"; exit 1 }
log=$app_root/Debug/FreezeLog.swift
[[ -f $log ]] || { print "no FreezeLog: freezes over a second are not saved"; exit 1 }
grep -q "HangStack.capture()" $log || { print "a saved freeze does not say where the code was stuck"; exit 1 }
grep -q "TouchLog.recentLines()" $log || { print "a saved freeze does not say what was going on"; exit 1 }
grep -q "screen()" $log || { print "a saved freeze does not say which screen was shown"; exit 1 }
grep -q "MXMetricManager.shared.add" $log && grep -q "hangDiagnostics" $log && grep -q "jsonRepresentation()" $log || { print "iOS hang reports (MetricKit) are not saved as JSON"; exit 1 }
grep -q "FreezeLog.listenForHangReports()" $app || { print "MetricKit hang reports are never listened for"; exit 1 }
grep -q 'settingsPage("Debug"' Backroom/Views/Settings/BackendSettingsView.swift || { print "Settings has no Debug page to share the freeze log"; exit 1 }
grep -q "ShareKit.present" $log || { print "the freeze log can't be shared from Settings"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -D DEBUG -o $tmpdir/freeze-log Backroom/Debug/FreezeEntry.swift scripts/tests/freeze-log/main.swift 2>&1 || exit 1
$tmpdir/freeze-log
