#!/bin/sh
cd "$(dirname "$0")/../website" || exit 1
status=0
if grep -nF '{{' ./*.html | grep -vF '{{EFFECTIVE_DATE}}'; then
  echo "FAIL: unfilled {{placeholder}} left in website/*.html (only {{EFFECTIVE_DATE}} on the legal pages is allowed, until release)"
  status=1
fi
if grep -n -i -E 'your music\. your|your <em>room' ./*.html; then
  echo "FAIL: the old slogan is back in website/"
  status=1
fi
if grep -nF 'proton.me' ./*.html; then
  echo "FAIL: old proton.me address left in website/*.html"
  status=1
fi
if grep -n -i -E 'alex|xcode|cursor|autofix|tweet|granola|willow|openai' $(ls ./*.html | grep -v '^./agents.html$') ./site.js ||
   sed -e 's/data-agent="cursor"//g' -e 's/agent-tab-cursor//g' -e 's/>Cursor</></g' -e 's/"Cursor"/""/g' ./agents.html | grep -n -i -E 'alex|xcode|cursor|autofix|tweet|granola|willow|openai'; then
  echo "FAIL: reference-site wording left in website/"
  status=1
fi
if grep -n -E 'menu-toggle|mobile-nav' ./*.html ./site.js ./styles.css; then
  echo "FAIL: website toolbar links go in the toolbar, never a menu button"
  status=1
fi
emoji=$(python3 -c "import glob,re,sys;e=re.compile('[\\U0001F000-\\U0001FAFF\\u2600-\\u27BF]');b=[f for f in glob.glob('*.html')+['site.js'] if e.search(open(f,encoding='utf-8').read())];print(*b);sys.exit(1 if b else 0)" 2>&1)
if [ $? -ne 0 ]; then
  [ -n "$emoji" ] && printf '%s\n' "$emoji"
  echo "FAIL: emoji on the website, or the emoji check could not read a file; use the shared .icon SVGs"
  status=1
fi
if [ "$(grep -c -E "window\.scrollTo|window\.scrollBy|window\.addEventListener\('wheel'" ./site.js)" -gt 2 ]; then
  echo "FAIL: the only script that moves the page is the one first-scroll settle onto the screenshots"
  status=1
fi
if grep -n -B2 "scroll-snap-type: y" ./styles.css; then
  echo "FAIL: the page itself never snaps (owner: overshoots and jumps back); only the carousel may"
  status=1
fi
if grep -n -E "track\.addEventListener\('(wheel|pointermove)'" ./site.js; then
  echo "FAIL: the carousel swipes with the browser's own scrolling (CSS scroll-snap), not script"
  status=1
fi
if [ "$status" -eq 0 ]; then
  echo "OK: no placeholders, no proton.me, no reference-site wording in website/"
fi
exit "$status"
