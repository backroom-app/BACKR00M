#!/bin/zsh
cd "$(dirname "$0")/.." || exit 1
DEVICE=${AMR_DEVICE:-00008110-001604603645A01E}
TEAM=${AMR_TEAM:-LZ47QLAB4J}
ONLY=(${@:-StoreTests SavedFileTests})
args=()
for t in $ONLY; do args+=(-only-testing:AppleMusicReplicaTests/$t); done
scripts/ensure-metal-toolchain.sh || exit 1
xcodebuild test -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -destination "id=$DEVICE" -derivedDataPath build/unit-tests \
  -allowProvisioningUpdates DEVELOPMENT_TEAM="$TEAM" $args 2>&1 \
  | grep -E "Test Case .*(passed|failed)|error:|XCTAssert|Executed|TEST (SUCCEEDED|FAILED)|\*\* "
exit ${pipestatus[1]}
