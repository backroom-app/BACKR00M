#!/bin/zsh
cd "$(dirname "$0")/.." || exit 1
[ -n "$AMR_PHONE_LOCKED" ] || AMR_PHONE_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-phone.lockfile "$PWD/scripts/unit-tests.sh" "$@"
DEVICE=${AMR_DEVICE:-00008110-001604603645A01E}
TEAM=${AMR_TEAM:-LZ47QLAB4J}
if (( $# )); then ONLY=("$@"); else ONLY=(StoreTests SavedFileTests LibraryFirstScreenTests AlbumGroupingTests); fi
args=()
for t in $ONLY; do args+=(-only-testing:AppleMusicReplicaTests/$t); done
scripts/ensure-metal-toolchain.sh || exit 1
xcodegen generate --quiet || exit 1
out=$(mktemp)
/usr/bin/lockf -k -t 3600 /tmp/amr-build.lockfile xcodebuild test -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -destination "id=$DEVICE" -derivedDataPath "$HOME/Library/Developer/Xcode/DerivedData/amr-build" \
  -allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" $args > "$out" 2>&1
code=$?
grep -a -E "Test Case .*(passed|failed)|error:|^ld: |^Undefined symbol|^duplicate symbol|XCTAssert|Executed|TEST (SUCCEEDED|FAILED)|\*\* " "$out"
ran=$(grep -a -E "^Test Case .*(passed|failed)" "$out" | wc -l | tr -d ' ')
rm -f "$out"
(( code == 0 )) || exit $code
(( ran > 0 )) || { echo "unit-tests: 0 tests ran (filter matched nothing)"; exit 1; }
echo "unit-tests: $ran ran"
