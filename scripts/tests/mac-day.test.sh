#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT
fail=0
bin=$tmpdir/bin
mkdir -p $bin
print -r -- '#!/bin/sh
echo "xcodebuild $*" >> "$FAKE_CALLS"
[ "$1" = -version ] && { echo "Xcode 26.3"; exit 0; }
case " $* " in
  *" generic/platform=iOS "*) [ "$FAKE_FAIL" = phone ] && exit 65 ;;
  *" test "*) echo "Executed 12 tests, with 0 failures"; [ "$FAKE_FAIL" = tests ] && exit 65 ;;
esac
exit 0' > $bin/xcodebuild
print -r -- '#!/bin/sh
echo "xcrun $*" >> "$FAKE_CALLS"
if [ "$FAKE_SIM" = none ]; then echo "{\"devices\": {}}"; exit 0; fi
echo "{\"devices\": {\"com.apple.CoreSimulator.SimRuntime.iOS-26-1\": [{\"name\": \"iPhone 17\", \"udid\": \"SIM-UDID\", \"isAvailable\": true}]}}"' > $bin/xcrun
print -r -- '#!/bin/sh
echo "xcodegen $*" >> "$FAKE_CALLS"' > $bin/xcodegen
print -r -- '#!/bin/sh
exit 0' > $bin/swiftlint
print -r -- '#!/bin/sh
[ "$1" = -m ] && { echo "${FAKE_ARCH:-arm64}"; exit 0; }
exec /bin/uname "$@"' > $bin/uname
chmod +x $bin/*
root=$tmpdir/root
mkdir -p $root/scripts/screens
print -r -- '#!/bin/sh
echo "gate $*" >> "$FAKE_CALLS"
echo "gate: 376 steps ran, 0 failed"
[ "$FAKE_FAIL" = gate ] && exit 1
exit 0' > $root/gate.sh
chmod +x $root/gate.sh
print -r -- '#!/bin/sh
echo "metal" >> "$FAKE_CALLS"
[ "$FAKE_FAIL" = metal ] && exit 1
exit 0' > $root/scripts/ensure-metal-toolchain.sh
chmod +x $root/scripts/ensure-metal-toolchain.sh
print -r -- 'import os, sys
open(os.environ["FAKE_CALLS"], "a").write("take.py " + " ".join(sys.argv[1:]) + "\n")
os.makedirs(os.path.join(sys.argv[-1], "pass1"), exist_ok=True)
open(os.path.join(sys.argv[-1], "pass1", "terms.png"), "w").write("png")
sys.exit(1 if os.environ.get("FAKE_FAIL") == "screens" else 0)' > $root/scripts/screens/take.py
day() {
  local name=$1; shift
  rm -f $tmpdir/$name.calls
  env PATH=$bin:$PATH FAKE_CALLS=$tmpdir/$name.calls MAC_DAY_ROOT=$root MAC_DAY_OUT=$tmpdir/$name "$@" zsh scripts/mac-day.sh > $tmpdir/$name.out 2>&1
}
calls() { cat $tmpdir/$1.calls 2>/dev/null }

day good; code=$?
(( code == 0 )) || { print -r -- "FAIL: an all-green Mac day exited $code: $(cat $tmpdir/good.out)"; fail=1 }
for step in "tools" "Metal tools mounted" "project from project.yml" "build for the phone" "gate, both step lists" "build for the simulator" "pictures of every named screen" "app tests on the simulator"; do
  grep -q "^PASS  $step" $tmpdir/good/summary.txt || { print -r -- "FAIL: the summary has no PASS line for '$step': $(cat $tmpdir/good/summary.txt)"; fail=1 }
done
[[ $(calls good | grep -n -m1 -E "^metal$" | cut -d: -f1) -lt $(calls good | grep -n -m1 "generic/platform=iOS" | cut -d: -f1) ]] || { print -r -- "FAIL: the Metal tools were not mounted before the first build: $(calls good)"; fail=1 }
grep -q "everything passed" $tmpdir/good/summary.txt || { print -r -- "FAIL: an all-green day does not say so"; fail=1 }
[[ -f $tmpdir/good/screens/pass1/terms.png ]] || { print -r -- "FAIL: the pictures are not in the day's folder"; fail=1 }
calls good | grep -q "^take.py run SIM-UDID build/mac-day-sim/Build/Products/Debug-iphonesimulator/Backroom.app $tmpdir/good/screens$" || { print -r -- "FAIL: take.py did not get the simulator, the simulator app and the day's folder: $(calls good)"; fail=1 }
calls good | grep -q "^gate $" || { print -r -- "FAIL: the gate did not run with both step lists (no arguments): $(calls good)"; fail=1 }
calls good | grep "^xcodebuild test " | grep -q -- "-only-testing:BackroomTests" || { print -r -- "FAIL: the app tests did not run BackroomTests on the simulator: $(calls good)"; fail=1 }
calls good | grep "^xcodebuild test " | grep -q -- "id=SIM-UDID" || { print -r -- "FAIL: the app tests did not run on the picked simulator"; fail=1 }
grep -q "Executed 12 tests" $tmpdir/good/summary.txt || { print -r -- "FAIL: the summary does not count the app tests"; fail=1 }
grep -q "376 steps ran" $tmpdir/good/summary.txt || { print -r -- "FAIL: the summary does not count the gate's steps"; fail=1 }

for what in metal phone gate screens tests; do
  day bad-$what FAKE_FAIL=$what; code=$?
  (( code != 0 )) || { print -r -- "FAIL: a failing $what step still exited 0"; fail=1 }
  grep -q "^FAIL " $tmpdir/bad-$what/summary.txt || { print -r -- "FAIL: a failing $what step has no FAIL line: $(cat $tmpdir/bad-$what/summary.txt)"; fail=1 }
  grep -q "^PASS  app tests\|^FAIL  app tests" $tmpdir/bad-$what/summary.txt || { print -r -- "FAIL: a failing $what step stopped the steps after it"; fail=1 }
done

day intel FAKE_ARCH=x86_64; code=$?
(( code != 0 )) || { print -r -- "FAIL: an Intel Mac was not refused"; fail=1 }
grep -q "Apple silicon" $tmpdir/intel/summary.txt || { print -r -- "FAIL: the refusal does not name Apple silicon: $(cat $tmpdir/intel/summary.txt)"; fail=1 }
calls intel | grep -q "build" && { print -r -- "FAIL: an Intel Mac still built: $(calls intel)"; fail=1 }

day nosim FAKE_SIM=none; code=$?
(( code != 0 )) || { print -r -- "FAIL: a Mac with no iPhone simulator exited 0"; fail=1 }
grep -q "^FAIL  simulator" $tmpdir/nosim/summary.txt || { print -r -- "FAIL: a missing simulator is not named"; fail=1 }

[[ $fail -eq 0 ]] && print "mac-day: ok"
exit $fail
