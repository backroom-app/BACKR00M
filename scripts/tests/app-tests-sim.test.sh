#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
bin=$tmpdir/bin
root=$tmpdir/root
mkdir -p $bin $root/scripts
cp scripts/app-tests-sim.sh scripts/skip-step.sh $root/scripts/
print -r -- '#!/bin/sh
exit 0' > $root/scripts/ensure-metal-toolchain.sh
chmod +x $root/scripts/*.sh
print -r -- '#!/bin/sh
echo "xcodebuild $*" >> "$FAKE_CALLS"
case "$1" in
  build-for-testing) [ "$FAKE_FAIL" = build ] && { echo "Foo.swift:1:1: error: no such thing"; exit 65; } ;;
  test-without-building) exit "${FAKE_TEST_CODE:-0}" ;;
esac
exit 0' > $bin/xcodebuild
print -r -- '#!/bin/sh
echo "xcrun $*" >> "$FAKE_CALLS"
case "$1 $2" in
  "simctl list") cat "$FAKE_DEVICES" ;;
  "simctl create") echo NEW-UDID ;;
  "xcresulttool get") [ -f "$FAKE_SUMMARY" ] && cat "$FAKE_SUMMARY" || exit 1 ;;
esac
exit 0' > $bin/xcrun
print -r -- '#!/bin/sh
exit 0' > $bin/xcodegen
chmod +x $bin/*
print -r -- '{"devices": {"com.apple.CoreSimulator.SimRuntime.iOS-27-3": [
  {"name": "iPhone 18 Pro Max", "udid": "OTHER", "isAvailable": true, "deviceTypeIdentifier": "com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro-Max"}],
 "com.apple.CoreSimulator.SimRuntime.iOS-26-1": [
  {"name": "Backroom gate tests", "udid": "MINE", "isAvailable": true, "deviceTypeIdentifier": "x"}]}}' > $tmpdir/with-mine.json
print -r -- '{"devices": {"com.apple.CoreSimulator.SimRuntime.iOS-26-1": [
  {"name": "iPhone 17", "udid": "OLD", "isAvailable": true, "deviceTypeIdentifier": "com.apple.CoreSimulator.SimDeviceType.iPhone-17"}],
 "com.apple.CoreSimulator.SimRuntime.iOS-27-3": [
  {"name": "iPhone 18 Pro Max", "udid": "OTHER", "isAvailable": true, "deviceTypeIdentifier": "com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro-Max"}]}}' > $tmpdir/without-mine.json
print -r -- '{"devices": {}}' > $tmpdir/none.json
summary() { print -r -- "{\"passedTests\": $1, \"failedTests\": $2, \"skippedTests\": 0, \"totalTestCount\": $(( $1 + $2 )), \"testFailures\": [$3]}" > $tmpdir/$4.json }
summary 570 0 "" green
summary 569 1 '{"testIdentifierString": "ModuleEngineTests/testA()", "failureText": "XCTAssertEqual failed"}' red
summary 0 0 "" empty
run() {
  local name=$1; shift
  rm -f $tmpdir/$name.calls
  env PATH=$bin:$PATH AMR_SIMTESTS_LOCKED=1 AMR_GUARD_ROOT=$root FAKE_CALLS=$tmpdir/$name.calls \
    FAKE_DEVICES=$tmpdir/with-mine.json FAKE_SUMMARY=$tmpdir/green.json "$@" zsh $root/scripts/app-tests-sim.sh > $tmpdir/$name.out 2>&1
}
calls() { cat $tmpdir/$1.calls 2>/dev/null }
out() { cat $tmpdir/$1.out }

run green; code=$?
(( code == 0 )) || { print -r -- "FAIL: an all-green run exited $code: $(out green)"; fail=1 }
out green | grep -q "570 passed, 0 failed" || { print -r -- "FAIL: a green run does not count its tests: $(out green)"; fail=1 }
calls green | grep "^xcodebuild test-without-building" | grep -q -- "id=MINE" || { print -r -- "FAIL: the tests did not run on the gate's own simulator, even with a newer one there: $(calls green)"; fail=1 }
calls green | grep "^xcodebuild test-without-building" | grep -q -- "-only-testing:BackroomTests" || { print -r -- "FAIL: the run is not the BackroomTests bundle: $(calls green)"; fail=1 }
calls green | grep "^xcodebuild build-for-testing" | grep -q -- "CODE_SIGN_IDENTITY=-" || { print -r -- "FAIL: the bundle is not signed ad hoc, so the Keychain tests cannot pass: $(calls green)"; fail=1 }
calls green | grep -q "simctl create" && { print -r -- "FAIL: a simulator was made though the gate's own was there: $(calls green)"; fail=1 }

run fresh FAKE_DEVICES=$tmpdir/without-mine.json; code=$?
(( code == 0 )) || { print -r -- "FAIL: a Mac without the gate's simulator exited $code: $(out fresh)"; fail=1 }
calls fresh | grep -q '^xcrun simctl create Backroom gate tests com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro-Max com.apple.CoreSimulator.SimRuntime.iOS-27-3$' || { print -r -- "FAIL: the simulator was not made from the newest iPhone and runtime: $(calls fresh)"; fail=1 }
calls fresh | grep "^xcodebuild test-without-building" | grep -q -- "id=NEW-UDID" || { print -r -- "FAIL: the tests did not run on the simulator just made: $(calls fresh)"; fail=1 }

run red FAKE_SUMMARY=$tmpdir/red.json FAKE_TEST_CODE=65; code=$?
(( code != 0 )) || { print -r -- "FAIL: a failing test still passed the step"; fail=1 }
out red | grep -q "^FAIL ModuleEngineTests/testA(): XCTAssertEqual failed" || { print -r -- "FAIL: a failing test is not named with its failure: $(out red)"; fail=1 }

run redzero FAKE_SUMMARY=$tmpdir/red.json; code=$?
(( code != 0 )) || { print -r -- "FAIL: a failed test passed the step because xcodebuild exited 0"; fail=1 }

run empty FAKE_SUMMARY=$tmpdir/empty.json; code=$?
(( code != 0 )) || { print -r -- "FAIL: a run where no test ran passed the step"; fail=1 }
out empty | grep -q "no test ran" || { print -r -- "FAIL: a run with no tests does not say so: $(out empty)"; fail=1 }

run noresult FAKE_SUMMARY=$tmpdir/missing.json; code=$?
(( code != 0 )) || { print -r -- "FAIL: a run with no result bundle passed the step"; fail=1 }

run crashed FAKE_TEST_CODE=65; code=$?
(( code != 0 )) || { print -r -- "FAIL: xcodebuild failing passed the step though the summary was green"; fail=1 }

run broken FAKE_FAIL=build; code=$?
(( code != 0 )) || { print -r -- "FAIL: a bundle that does not build passed the step"; fail=1 }
out broken | grep -q "error: no such thing" || { print -r -- "FAIL: the build errors are not shown: $(out broken)"; fail=1 }
calls broken | grep -q "test-without-building" && { print -r -- "FAIL: tests ran after the build failed"; fail=1 }

run nosim FAKE_DEVICES=$tmpdir/none.json; code=$?
(( code != 0 )) || { print -r -- "FAIL: a Mac with no iPhone simulator passed the step"; fail=1 }
out nosim | grep -q "no iPhone simulator" || { print -r -- "FAIL: a Mac with no simulator is not told what to install: $(out nosim)"; fail=1 }

(( fail == 0 )) && print -r -- "app-tests-sim: ok"
exit $fail
