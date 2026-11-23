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
if grep -n -i -E 'alex|xcode|cursor|autofix|tweet|granola|willow|openai' ./*.html ./site.js; then
  echo "FAIL: reference-site wording left in website/"
  status=1
fi
if [ "$status" -eq 0 ]; then
  echo "OK: no placeholders, no proton.me, no reference-site wording in website/"
fi
exit "$status"
