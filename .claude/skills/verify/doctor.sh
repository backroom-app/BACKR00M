#!/bin/bash
DEVICE=FF21BA15-09C3-540F-83CC-702FA21B0F90
BUNDLE=com.thirdparty.musicreplica
BASE=https://vijczwrpucywnpjxfoex.supabase.co
fail=0
state=$(xcrun devicectl list devices 2>/dev/null | grep "$DEVICE" | grep -c "available")
if [ "$state" = "1" ]; then echo "ok   phone available"; else echo "FAIL phone not available (unlock it, same Wi-Fi or cable)"; fail=1; fi
if xcrun devicectl device info apps --device "$DEVICE" 2>/dev/null | grep -q "$BUNDLE"; then echo "ok   app installed ($BUNDLE)"; else echo "FAIL app not installed on phone"; fail=1; fi
command -v pymobiledevice3 >/dev/null && echo "ok   pymobiledevice3 present" || { echo "FAIL pymobiledevice3 missing"; fail=1; }
code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' -X POST "$BASE/functions/v1/finish-upload" -H 'content-type: application/json' -d '{}')
if [ "$code" = "401" ]; then echo "ok   backend answers (finish-upload 401 without login)"; else echo "FAIL backend gave $code, expected 401"; fail=1; fi
echo "note: other session's uncommitted edits: $(git -C /Users/ab/Projects/AppleMusicReplica status --short | grep -c '^ M') files"
exit $fail
