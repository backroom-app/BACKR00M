#!/bin/bash
accounts=$(defaults read com.apple.dt.Xcode DVTDeveloperAccountManagerAppleIDLists 2>/dev/null | grep -c "@\|identifier" || true)
soonest=""
for f in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"/*.mobileprovision; do
  [ -e "$f" ] || continue
  d=$(security cms -D -i "$f" 2>/dev/null | plutil -extract ExpirationDate raw -o - - 2>/dev/null) || continue
  if [ -z "$soonest" ] || [[ "$d" < "$soonest" ]]; then soonest=$d; fi
done
line="xcode-accounts=$accounts profiles-expire=${soonest:-none}"
if [ "${1:-}" = "--log" ]; then echo "$(date '+%F %T') $line" >> "$2"; fi
echo "$line"
if [ "$accounts" = "0" ]; then
  echo "WARNING: Xcode has no signed-in account. Installs stop working when the profiles above expire. Xcode > Settings > Accounts > +" >&2
  exit 1
fi
