#!/bin/bash
set -e
plist="$TARGET_BUILD_DIR/$INFOPLIST_PATH"
commit=${AMR_STAMP_COMMIT:-$("$SRCROOT/scripts/build-label.sh" "$SRCROOT")}
built=${AMR_STAMP_BUILT_AT:-$(date "+%b %-d %-I:%M %p")}
buddy=${AMR_PLISTBUDDY:-/usr/libexec/PlistBuddy}
"$buddy" -c "Delete :AMRCommit" "$plist" 2>/dev/null || true
"$buddy" -c "Delete :AMRBuiltAt" "$plist" 2>/dev/null || true
"$buddy" -c "Add :AMRCommit string $commit" "$plist"
"$buddy" -c "Add :AMRBuiltAt string $built" "$plist"
