#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
command -v xcodebuild >/dev/null 2>&1 || exec zsh scripts/skip-step.sh "app-tests-sim: no xcodebuild, skipped"
[[ -n $AMR_SIMTESTS_LOCKED ]] || AMR_SIMTESTS_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile zsh "$PWD/scripts/app-tests-sim.sh" "$@"
name=${AMR_SIM_NAME:-Backroom gate tests}
DD=${AMR_SIM_DERIVED:-$HOME/Library/Developer/Xcode/DerivedData/amr-gate-tests}
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
pick() {
  xcrun simctl list devices available -j 2>/dev/null | python3 -I -c '
import json, sys
name = sys.argv[1]
rows = []
for runtime, devices in json.load(sys.stdin).get("devices", {}).items():
    if ".iOS-" not in runtime:
        continue
    version = [int(p) for p in runtime.rsplit(".iOS-", 1)[1].split("-")]
    for d in devices:
        if d.get("isAvailable") and (d["name"] == name or d["name"].startswith("iPhone")):
            rows.append((d["name"] == name, version, d["name"], d["udid"], d.get("deviceTypeIdentifier", ""), runtime))
rows.sort()
if rows:
    mine, _, _, udid, kind, runtime = rows[-1]
    print(("udid " + udid) if mine else ("make " + kind + " " + runtime))
' "$name"
}
choice=$(pick)
case $choice in
  udid\ *) udid=${choice#udid } ;;
  make\ *)
    set -- ${=choice#make }
    udid=$(xcrun simctl create "$name" "$1" "$2") || { print -r -- "app-tests-sim: could not make the simulator \"$name\" ($1, $2)"; exit 1 } ;;
  *) print -r -- "app-tests-sim: no iPhone simulator; install one: xcodebuild -downloadPlatform iOS"; exit 1 ;;
esac
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
if ! xcodebuild build-for-testing -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
    -destination "id=$udid" -derivedDataPath "$DD" -only-testing:BackroomTests \
    CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO AMR_STAMP_COMMIT=sim AMR_STAMP_BUILT_AT=sim > $tmpdir/build.log 2>&1; then
  grep -aE '(error|fatal error):' $tmpdir/build.log | sort -u | head -100
  tail -20 $tmpdir/build.log
  print -r -- "app-tests-sim: the BackroomTests bundle did not build"
  exit 1
fi
xcodebuild test-without-building -project Backroom.xcodeproj -scheme Backroom \
  -destination "id=$udid" -derivedDataPath "$DD" -only-testing:BackroomTests \
  -parallel-testing-enabled NO -test-timeouts-enabled YES -default-test-execution-time-allowance 120 \
  -resultBundlePath $tmpdir/tests.xcresult > $tmpdir/test.log 2>&1
code=$?
xcrun simctl shutdown "$udid" >/dev/null 2>&1
xcrun xcresulttool get test-results summary --path $tmpdir/tests.xcresult > $tmpdir/summary.json 2>/dev/null
python3 -I -c '
import json, sys
code = int(sys.argv[2])
try:
    s = json.load(open(sys.argv[1]))
except Exception:
    print("app-tests-sim: no test results (xcodebuild exit %d)" % code)
    sys.exit(1)
passed, failed = s.get("passedTests", 0), s.get("failedTests", 0)
for f in s.get("testFailures", []):
    print("FAIL %s: %s" % (f.get("testIdentifierString"), " ".join(f.get("failureText", "").split())[:300]))
print("app-tests-sim: %d passed, %d failed, %d skipped of %d" % (passed, failed, s.get("skippedTests", 0), s.get("totalTestCount", 0)))
if passed == 0:
    print("app-tests-sim: no test ran")
sys.exit(1 if failed or passed == 0 or code else 0)
' $tmpdir/summary.json $code || { tail -15 $tmpdir/test.log; exit 1 }
