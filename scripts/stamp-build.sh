#!/bin/bash
set -e
plist="$TARGET_BUILD_DIR/$INFOPLIST_PATH"
commit=$(git -C "$SRCROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)
if [ -n "$(git -C "$SRCROOT" status --porcelain --untracked-files=no 2>/dev/null)" ] ||
  [ -n "$(git -C "$SRCROOT" ls-files --others --exclude-standard -- AppleMusicReplica docs/legal 2>/dev/null)" ]; then
  commit="$commit+dirty"
fi
built=$(date "+%b %-d %-I:%M %p")
buddy=/usr/libexec/PlistBuddy
"$buddy" -c "Delete :AMRCommit" "$plist" 2>/dev/null || true
"$buddy" -c "Delete :AMRBuiltAt" "$plist" 2>/dev/null || true
"$buddy" -c "Add :AMRCommit string $commit" "$plist"
"$buddy" -c "Add :AMRBuiltAt string $built" "$plist"
