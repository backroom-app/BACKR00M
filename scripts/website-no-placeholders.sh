#!/bin/sh
cd "$(dirname "$0")/../website" || exit 1
status=0
if grep -nF '{{' ./*.html; then
  echo "FAIL: unfilled {{placeholder}} left in website/*.html"
  status=1
fi
if grep -nF 'proton.me' ./*.html; then
  echo "FAIL: old proton.me address left in website/*.html"
  status=1
fi
if [ "$status" -eq 0 ]; then
  echo "OK: no placeholders and no proton.me in website/*.html"
fi
exit "$status"
