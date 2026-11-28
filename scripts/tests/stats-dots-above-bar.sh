#!/bin/zsh
# Opens Stats on the phone and checks the page dots sit above the music bar
# that is actually on screen (Apple's bottom accessory), not under it.
# Relaunches the app. Reads the DEBUG "stats dots" line from the touch log.
DEVICE=${AMR_DEVICE_UDID:-FF21BA15-09C3-540F-83CC-702FA21B0F90}
APP=com.thirdparty.musicreplica
out=$(mktemp -d)
xcrun devicectl device process launch --device $DEVICE --terminate-existing \
  --environment-variables '{"AMR_TAB":"radio"}' $APP >/dev/null 2>&1 || { echo "launch failed"; exit 1; }
perl -e 'select(undef,undef,undef,8)'
for try in 1 2 3; do
  xcrun devicectl device copy from --device $DEVICE --domain-type appDataContainer --domain-identifier $APP \
    --source Documents/amr-touch.log --destination $out/touch.log >/dev/null 2>&1 && break
  perl -e 'select(undef,undef,undef,2)'
done
[ -s $out/touch.log ] || { echo "log copy failed"; exit 1; }
line=$(grep "stats dots" $out/touch.log | tail -1)
echo "$line"
python3 - "$line" <<'PY' || exit 1
import re, sys
line = sys.argv[1]
m = re.search(r'anchorY=(-?\d+) bar=\(([^,]+), ([^,]+), ([^,]+), ([^)]+)\) originY=(-?\d+)', line)
if not m: sys.exit("FAIL: no stats dots line")
anchor, bx, by, bw, bh, oy = m.groups()
if 'inf' in by or float(bw) < 40: sys.exit("FAIL: dots aren't following the music bar on screen")
top = float(by) - float(oy)
if int(anchor) + 12 > top: sys.exit(f"FAIL: dots bottom {int(anchor)+12} is under the bar top {top}")
print(f"PASS: dots bottom {int(anchor)+12} above bar top {top}")
PY
