#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
app_root=Backroom
app=$app_root/App/BackroomApp.swift
grep -q 'guard let raw = ProcessInfo.processInfo.environment\["AMR_STALLS"\] else { return }' $app && { print "the freeze watchdog runs only when AMR_STALLS is set"; exit 1 }
sed -n '/^enum HangStack/,/^}/p' $app | grep -q "callStackSymbols" && { print "the hang signal handler builds symbol strings on the frozen thread (it can lock up inside malloc)"; exit 1 }
hang=$app_root/Debug/HangSignal.c
[[ -f $hang ]] || { print "FAIL the hang signal is not handled in plain C (HangSignal.c): Swift or Objective-C runtime work inside a signal handler aborts the app when the signal lands while the main thread holds a runtime lock"; exit 1 }
sed -n '/^enum HangStack/,/^}/p' $app | grep -qE '(^|[^_])signal\(|sigaction|Latch|backtrace\(' && { print "FAIL HangStack handles the hang signal in Swift; amr_hang_signal_install and amr_hang_signal_capture (HangSignal.c) do"; exit 1 }
calls=$(awk '/^static void amr_hang_handler\(int sig, siginfo_t \*info, void \*context\) \{/ { on = 1; next } on && /^}/ { exit } on' $hang | grep -v '^#' | grep -oE '[A-Za-z_][A-Za-z0-9_]*\(' | tr -d '(' | sort -u | tr '\n' ' ')
[[ $calls == '__darwin_arm_thread_state64_get_pc backtrace write ' ]] || { print "FAIL the hang signal handler calls more than backtrace, write and the stopped thread's program counter ($calls): only async-signal-safe work belongs in it, the symbols are made after it"; exit 1 }
grep -qF '#include "../Debug/HangSignal.h"' $app_root/Vitrine/Vitrine-Bridging-Header.h || { print "FAIL the app cannot call the C hang signal (HangSignal.h is not in the bridging header)"; exit 1 }
log=$app_root/Debug/FreezeLog.swift
[[ -f $log ]] || { print "no FreezeLog: freezes over a second are not saved"; exit 1 }
grep -q "HangStack.capture()" $log || { print "a saved freeze does not say where the code was stuck"; exit 1 }
grep -q "TouchLog.recentLines()" $log || { print "a saved freeze does not say what was going on"; exit 1 }
grep -q "MXMetricManager.shared.add" $log && grep -q "hangDiagnostics" $log && grep -q "jsonRepresentation()" $log || { print "iOS hang reports (MetricKit) are not saved as JSON"; exit 1 }
grep -q "FreezeLog.listenForHangReports()" $app || { print "MetricKit hang reports are never listened for"; exit 1 }
grep -q 'settingsPage("Debug"' Backroom/Views/Settings/BackendSettingsView.swift || { print "Settings has no Debug page to share the freeze log"; exit 1 }
grep -q "ShareKit.present" $log || { print "the freeze log can't be shared from Settings"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -D DEBUG -o $tmpdir/freeze-log Backroom/Debug/FreezeEntry.swift Backroom/Debug/ScreenFacts.swift scripts/tests/freeze-log/main.swift 2>&1 || exit 1
$tmpdir/freeze-log || exit 1
${CC:-clang} -DDEBUG -rdynamic -pthread -o $tmpdir/hang-signal $hang scripts/tests/freeze-log/hang-signal.c 2>&1 || exit 1
$tmpdir/hang-signal
