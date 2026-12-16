#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
core=$app/Backend/Support/Lantern.swift
test=$PWD/scripts/tests/lantern/main.swift
shared=$PWD/scripts/tests/lantern/server-token.json
fail=0

python3 - "$shared" <<'EOF' || fail=1
import base64, json, sys
try:
    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
    from cryptography.hazmat.primitives import serialization
except ImportError:
    print("lantern: python cryptography missing, the server pass was not checked in Python")
    sys.exit(0)
def unpadded(text):
    return base64.urlsafe_b64decode(text + "=" * (-len(text) % 4))
shared = json.load(open(sys.argv[1]))
body, signature = shared["token"].split(".")
payload = unpadded(body)
raw = base64.b64decode(shared["public_key"])
seed = Ed25519PrivateKey.from_private_bytes(bytes.fromhex(shared["test_seed_hex"]))
fail = 0
def expect(ok, what):
    global fail
    if not ok:
        print("FAIL " + what)
        fail = 1
expect(seed.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw) == raw,
       "the server's test seed makes its public key (Python)")
expect(payload == shared["payload_json"].encode(), "the server's test pass carries its payload bytes (Python)")
try:
    Ed25519PublicKey.from_public_bytes(raw).verify(unpadded(signature), payload)
except Exception:
    expect(False, "the server's test pass signature checks out (Python)")
fields = json.loads(payload)
expect(list(fields) == ["v", "sub", "dev", "f", "iat", "exp"], "the pass fields are v, sub, dev, f, iat, exp in that order")
expect(fields["v"] == 1 and fields["sub"] == shared["user"] and fields["dev"] == shared["device"]
       and fields["f"] == shared["features"] and fields["iat"] == shared["iat"] and fields["exp"] == shared["exp"],
       "the pass fields match the shared file")
expect(fields["exp"] - fields["iat"] <= 7 * 86400, "the server's test pass lasts at most 7 days")
expect("=" not in shared["token"] and "+" not in shared["token"] and "/" not in shared["token"],
       "the pass is base64url with no padding")
sys.exit(fail)
EOF

out=$tmpdir/lantern-test
dev=$tmpdir/lantern-device
testKey=$(sed -n 's/^ *"public_key": *"\([A-Za-z0-9+/=]*\)".*/\1/p' $shared)
mkdir -p $tmpdir/device
sed "s|^    static let publicKey = \".*\"\$|    static let publicKey = \"$testKey\"|" $core > $tmpdir/device/Lantern.swift
grep -qF "publicKey = \"$testKey\"" $tmpdir/device/Lantern.swift || { echo "FAIL the device test could not give Lantern.swift the test key"; fail=1 }
store=$app/Backend/Support/Lantern+Store.swift
sed '/^import StoreKit$/d' $store > $tmpdir/device/Lantern+Store.swift
grep -qx 'import StoreKit' $store && ! grep -q 'StoreKit' $tmpdir/device/Lantern+Store.swift ||
  { echo "FAIL the device test could not swap the App Store for its stand-in"; fail=1 }
phone=$app/Backend/Support/Lantern+Device.swift
sed -e 's|return TimeInterval(started\.tv_sec) + TimeInterval(started\.tv_usec) / 1_000_000$|return TestClock.boot|' \
  -e 's|return Date()\.timeIntervalSince1970 - sinceBoot()$|return TestClock.boot|' \
  -e 's|return bootID(kernel: .*)$|return TestClock.bootID|' \
  -e 's/Date()\.timeIntervalSince1970/TestClock.wall/g' -e 's/ProcessInfo\.processInfo\.systemUptime/TestClock.uptime/g' \
  -e 's|TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000|TestClock.uptime|' \
  $phone > $tmpdir/device/Lantern+Device.swift
grep -q 'TestClock.wall' $tmpdir/device/Lantern+Device.swift && grep -q 'TestClock.uptime' $tmpdir/device/Lantern+Device.swift &&
  ! grep -qE 'Date\(|systemUptime|clock_gettime|tv_usec' $tmpdir/device/Lantern+Device.swift ||
  { echo "FAIL the device test could not give Lantern+Device.swift its own clocks"; fail=1 }
[[ $(grep -c 'return TestClock.boot$' $tmpdir/device/Lantern+Device.swift) -eq 2 ]] ||
  { echo "FAIL the device test could not give Lantern+Device.swift its own boot time (the kernel's, and the stand-in off Darwin)"; fail=1 }
[[ $(grep -c 'return TestClock.bootID$' $tmpdir/device/Lantern+Device.swift) -eq 2 ]] &&
  ! grep -q 'bootID(kernel:' $tmpdir/device/Lantern+Device.swift ||
  { echo "FAIL the device test could not give Lantern+Device.swift its own boot id (the kernel's, and none off Darwin)"; fail=1 }
lanterns=($app/Backend/Support/Lantern+*.swift)
shopScreen=$app/Backend/Support/Lantern+Shop.swift
devices=($tmpdir/device/Lantern.swift $tmpdir/device/Lantern+Store.swift $tmpdir/device/Lantern+Device.swift
         ${${${lanterns:#$store}:#$phone}:#$shopScreen} $app/Core/Support/LanternOffer.swift
         $app/Core/Shared/Notice.swift $app/Core/Shared/ErrorNotice.swift $app/Core/Shared/Cancellation.swift
         $PWD/scripts/tests/lantern/device/*.swift)

steps() {
  local state=$1; shift
  for s in $@; do
    LANTERN_BOOT_ID=$boot_id LANTERN_KEYCHAIN=$tmpdir/$boot_id-$state.keychain \
      LANTERN_CALLS=$tmpdir/$boot_id-$state.calls LANTERN_SHOP=$tmpdir/$boot_id-$state.shop \
      "$dev" "$shared" ${(s.:.)s} | tee -a $tmpdir/steps.log
    (( pipestatus[1] )) && fail=1
  done
}
days() {
  local state=$1 first=$2 each=$3 count=$4 day
  steps $state $first
  for day in {1..$count}; do steps $state $each:$day; done
}
device_steps() {
  for boot_id in read unreadable; do each_device_steps; done
  grep -q '^FAIL' $tmpdir/steps.log && { echo "lantern: the device steps that failed:"; grep '^FAIL' $tmpdir/steps.log | head -30 }
}
each_device_steps() {
  steps replay replay
  steps clock clock
  days launch restart-paid restart-launch 5
  days minutes restart-paid restart-minutes 5
  days honest restart-paid restart-honest 5
  days steady restart-paid steady-honest 5
  steps offline restart-paid restart-offline
  days waited wait-paid wait-launch 5
  days waitedm wait-paid wait-minutes 5
  steps waitednone wait-paid wait-none
  steps setback wait-paid clock-back
  steps setahead wait-paid clock-ahead
  steps drift wait-paid boot-drift
  days harvest wait-paid harvest-plain 5
  days harvestn wait-paid harvest-other 5
  steps late wait-paid late-reply
  if [[ $boot_id == read ]]; then
    days aligned aligned-paid aligned-launch 5
    days alignedm aligned-paid aligned-minutes 5
    days restore aligned-paid restore-day 5
  else
    steps aligned aligned-paid aligned-launch
  fi
  steps slow wait-paid slow-reply
  steps stepped wait-paid step-online
  steps steppedoff wait-paid step-offline
  steps back wait-paid back-online
  steps ahead free-ahead
  steps heal restart-paid heal
  steps second restart-paid restart-same-second
  steps race race
  steps grant grant-free grant-restore
  steps quiet quiet-free quiet-again quiet-rules
  steps busy quiet-busy quiet-again
  steps claim claim-retry claim-signed-out
  steps launch claim-down claim-launch
  steps refused refused-first refused-again
  steps later refused-later
  steps renewals renewals-first renewals-again renewals-week-later
  steps owner refused-other refused-owner
  steps taken refused-taken
  steps unchecked unchecked-first unchecked-again
  steps zero zero-boot-id
  steps onesided one-sided-boot-id
  steps backoff restart-paid offline-backoff
  steps gap clock-in-gap
  steps savedid restart-paid saved-id-launch
}

print -r -- 'import CryptoKit' > $tmpdir/probe.swift
if swiftc -typecheck $tmpdir/probe.swift >/dev/null 2>&1; then
  if swiftc -swift-version 6 -o "$out" "$core" "$test" >$tmpdir/build.log 2>&1; then
    "$out" "$shared" || fail=1
  else
    echo "FAIL the Lantern pass test does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
  fi
  if swiftc -swift-version 6 -o "$dev" $devices >$tmpdir/build-device.log 2>&1; then
    device_steps
  else
    echo "FAIL the Lantern device test does not build:"; grep -m5 'error:' $tmpdir/build-device.log; fail=1
  fi
else
  pkg=$tmpdir/pkg
  mkdir -p $pkg/Sources/LanternCheck $pkg/Sources/LanternDevice
  cp "$core" "$test" $pkg/Sources/LanternCheck/
  cp $devices $pkg/Sources/LanternDevice/
  cat > $pkg/Package.swift <<'EOF'
// swift-tools-version:6.0
import PackageDescription
let crypto: Target.Dependency = .product(name: "Crypto", package: "swift-crypto")
let package = Package(
    name: "LanternCheck",
    dependencies: [.package(url: "https://github.com/apple/swift-crypto.git", exact: "3.10.0")],
    targets: [.executableTarget(name: "LanternCheck", dependencies: [crypto]),
              .executableTarget(name: "LanternDevice", dependencies: [crypto])]
)
EOF
  if ! swift package --package-path $pkg --scratch-path $tmpdir/build resolve >$tmpdir/resolve.log 2>&1; then
    scripts/skip-step.sh "lantern: skipped, no CryptoKit (swift-crypto could not be fetched)" || fail=1
  elif swift build --package-path $pkg --scratch-path $tmpdir/build >$tmpdir/build.log 2>&1; then
    $tmpdir/build/debug/LanternCheck "$shared" || fail=1
    dev=$tmpdir/build/debug/LanternDevice
    device_steps
  else
    echo "FAIL the Lantern pass test does not build:"; grep -m5 'error:' $tmpdir/build.log; fail=1
  fi
fi
exit $fail
