#!/bin/bash
BASE=https://vijczwrpucywnpjxfoex.supabase.co
OUT="$(cd "$(dirname "$0")" && pwd)/evidence/backend-$(date +%Y%m%d-%H%M%S).txt"
KEY=$(grep -o 'sb_publishable_[A-Za-z0-9_]*' /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Backend/Create/CreateService.swift | head -1)
fail=0
check() {
  local name=$1 want=$2 got=$3
  if [ "$got" = "$want" ]; then echo "PASS $name ($got)"; else echo "FAIL $name wanted $want got $got"; fail=1; fi
}
post() { curl -s -o /dev/null -m 20 -w '%{http_code}' -X POST "$BASE/functions/v1/$1" -H 'content-type: application/json' -d "$2"; }
{
  check "finish-upload needs login" 401 "$(post finish-upload '{}')"
  check "sign-upload needs login" 401 "$(post sign-upload '{}')"
  check "delete-account needs login" 401 "$(post delete-account '{}')"
  check "sign-play needs a track id" 400 "$(post sign-play '{}')"
  check "sign-play bad share token" 403 "$(post sign-play '{"track_id":"00000000-0000-0000-0000-000000000000","share_token":"nope"}')"
  for t in tracks drops share_links profiles reports blocks payments expenses; do
    check "anon cannot read $t" 401 "$(curl -s -o /dev/null -m 20 -w '%{http_code}' "$BASE/rest/v1/$t?select=*&limit=1" -H "apikey: $KEY")"
  done
  echo "RESULT $([ $fail = 0 ] && echo PASS || echo FAIL)"
} | tee "$OUT"
echo "evidence: $OUT"
exit $fail
