#!/bin/zsh
root=${MAC_DAY_ROOT:-${0:A:h}/..}
cd $root || exit 1
stamp=$(date +%Y-%m-%d-%H%M)
out=${MAC_DAY_OUT:-$PWD/mac-day/$stamp}
mkdir -p $out || exit 1
summary=$out/summary.txt
: > $summary
failed=0
say() { print -r -- "$1" | tee -a $summary }
result() {
  local name=$1 code=$2 log=$3
  if (( code == 0 )); then say "PASS  $name  ($log)"; else say "FAIL  $name, exit $code  ($log)"; failed=1; fi
}

say "mac-day: $(git rev-parse --short HEAD 2>/dev/null || print unknown) into $out"
missing=()
for tool in xcodebuild xcrun xcodegen swiftlint python3 git; do
  command -v $tool >/dev/null 2>&1 || missing+=($tool)
done
arch=$(uname -m)
[[ $arch == arm64 ]] || missing+=("an Apple silicon Mac (this one is $arch)")
if (( ${#missing} )); then
  say "FAIL  tools: missing ${(j:, :)missing}"
  say "mac-day: stopped before any build; install what is missing (Xcode from the App Store, then: brew install xcodegen swiftlint)"
  exit 1
fi
xcodebuild -version > $out/tools.log 2>&1
result tools $? tools.log
say "      $(head -1 $out/tools.log)"

scripts/ensure-metal-toolchain.sh > $out/metal.log 2>&1
result "Metal tools mounted" $? metal.log

xcodegen generate --quiet > $out/xcodegen.log 2>&1
result "project from project.yml" $? xcodegen.log

xcodebuild -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
  -destination 'generic/platform=iOS' -derivedDataPath build/mac-day-phone \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build > $out/phone-build.log 2>&1
result "build for the phone" $? phone-build.log

./gate.sh > $out/gate.log 2>&1
result "gate, both step lists" $? gate.log
say "      $(grep -E '^gate: [0-9]+ steps ran' $out/gate.log | tail -1)"

udid=$(xcrun simctl list devices available -j 2>/dev/null | python3 -I -c '
import json, sys
rows = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if ".iOS-" not in runtime:
        continue
    version = [int(p) for p in runtime.rsplit(".iOS-", 1)[1].split("-")]
    for d in devices:
        if d["name"].startswith("iPhone") and d.get("isAvailable"):
            rows.append((version, d["name"], d["udid"]))
rows.sort()
print(rows[-1][2] if rows else "")
')
if [[ -z $udid ]]; then
  say "FAIL  simulator: no iPhone simulator; install one: xcodebuild -downloadPlatform iOS"
  failed=1
else
  say "      simulator $udid"
  xcodebuild -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
    -destination "id=$udid" -derivedDataPath build/mac-day-sim \
    CODE_SIGNING_ALLOWED=NO AMR_STAMP_COMMIT=screens AMR_STAMP_BUILT_AT=screens build > $out/sim-build.log 2>&1
  code=$?
  result "build for the simulator" $code sim-build.log
  if (( code == 0 )); then
    python3 -I scripts/screens/take.py run $udid build/mac-day-sim/Build/Products/Debug-iphonesimulator/Backroom.app $out/screens > $out/screens.log 2>&1
    result "pictures of every named screen (screens/pass1)" $? screens.log
  fi
  xcodebuild test -project Backroom.xcodeproj -scheme Backroom -configuration Debug \
    -destination "id=$udid" -derivedDataPath build/mac-day-sim -only-testing:BackroomTests \
    -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO AMR_STAMP_COMMIT=screens AMR_STAMP_BUILT_AT=screens \
    -resultBundlePath $out/tests.xcresult > $out/app-tests.log 2>&1
  result "app tests on the simulator" $? app-tests.log
  say "      $(grep -aE 'Executed [0-9]+ tests?' $out/app-tests.log | tail -1 | sed 's/^ *//')"
fi

if (( failed )); then say "mac-day: something failed; send $summary and the named logs"; else say "mac-day: everything passed"; fi
exit $failed
