#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=Backroom
coordinator=$app/Backend/Playback/PlaybackCoordinator.swift

want='    func reportPlayFailure(_ error: Error, for track: MediaItem) {
        let fromModule = track.source.isStream && !track.isTrackerStream
        guard let report = PlainReason.report(error, provider: sourceName(for: track), online: NetworkPath.isOnline, fromModule: fromModule) else { return }
        if report.waitsForNetwork { waitingForNetwork = true }
        Toast.show(report.notice, action: report.opensModules ? Self.openModules : nil)
    }'

check() {
  local file=$1 root=$2 found uses
  [[ -f $file ]] || { print -r -- "no $file"; return 1 }
  [[ $(grep -c 'func reportPlayFailure(' $file) == 1 ]] || { print -r -- "reportPlayFailure is written once"; return 1 }
  found=$(awk '/^    func reportPlayFailure\(/ {on=1} on {print} on && /^    }$/ {exit}' $file)
  [[ $found == $want ]] || { print -r -- "a play failure shows what PlainReason.report says and waits for the network when it says so, nothing more (review M11); found:"; print -r -- "$found"; return 1 }
  uses=$(grep -rn 'PlainReason\.' $root --include='*.swift' | grep -v '/Core/Playback/PlainReason\.swift:')
  [[ $(print -r -- "$uses" | grep -c .) == 1 && $uses == *'PlainReason.report(error, provider: sourceName(for: track), online: NetworkPath.isOnline, fromModule: fromModule)'* ]] \
    || { print -r -- "the app reads PlainReason only through report, in reportPlayFailure (no second way to word or wait on a play failure):"; print -r -- "$uses"; return 1 }
}

out=$(check $coordinator $app) || { print -r -- "FAIL $out"; fail=1 }

mkdir -p $tmpdir/app/Backend/Playback $tmpdir/app/Core/Playback
cp $app/Core/Playback/PlainReason.swift $tmpdir/app/Core/Playback/
plant() {
  local name=$1 from=$2 to=$3
  python3 - $coordinator $tmpdir/app/Backend/Playback/PlaybackCoordinator.swift "$from" "$to" <<'PY'
import sys
src, dst, a, b = sys.argv[1:]
s = open(src).read()
a, b = a.replace("\\n", "\n"), b.replace("\\n", "\n")
if s.count(a) != 1:
    print(f"the plant's text is not in the coordinator once: {a!r}")
    sys.exit(1)
open(dst, "w").write(s.replace(a, b))
PY
  [[ $? == 0 ]] || { print -r -- "FAIL plant $name could not be placed"; fail=1; return }
  check $tmpdir/app/Backend/Playback/PlaybackCoordinator.swift $tmpdir/app >/dev/null && { print -r -- "FAIL the check misses plant $name"; fail=1 }
}
plant no-toast '        Toast.show(report.notice, action: report.opensModules ? Self.openModules : nil)\n' ''
plant no-wait '        if report.waitsForNetwork { waitingForNetwork = true }\n' ''
plant always-wait 'if report.waitsForNetwork { waitingForNetwork = true }' 'waitingForNetwork = true'
plant other-words 'Toast.show(report.notice, action:' 'Toast.show("Something went wrong.", action:'
plant no-modules 'action: report.opensModules ? Self.openModules : nil' 'action: nil'
plant always-modules 'action: report.opensModules ? Self.openModules : nil' 'action: Self.openModules'
plant never-from-module 'fromModule: fromModule)' 'fromModule: false)'
plant toast-later '        Toast.show(report.notice, action: report.opensModules ? Self.openModules : nil)\n    }' '    }\n    func later(_ report: PlayFailureReport) {\n        Toast.show(report.notice)\n    }'
plant own-wording 'guard let report = PlainReason.report(' 'if PlainReason.isOffline(error) { waitingForNetwork = true }\n        guard let report = PlainReason.report('
plant second-report 'func reportPlayFailure(_ error: Error, for track: MediaItem) {' 'func reportPlayFailure(_ error: Error) {}\n    func reportPlayFailure(_ error: Error, for track: MediaItem) {'
plant elsewhere 'private var waitingForNetwork = false' 'private var waitingForNetwork = false\n    private var said = PlainReason.playFailure(CancellationError(), provider: nil, online: nil)'

exit $fail
