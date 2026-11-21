#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
bad=0
for f in AppleMusicReplica/Views/MCUI/*.swift; do
  out=$(xcrun swiftc -parse -parse-as-library "$f" 2>&1 | grep ' error: ')
  [ -n "$out" ] && { echo "$out"; bad=1; }
done
[ $bad = 0 ] || { echo "MCUI files must parse: fix the file, don't comment it out."; exit 1; }
