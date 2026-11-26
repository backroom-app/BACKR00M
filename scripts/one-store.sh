#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-AppleMusicReplica}
baseline=${ONE_STORE_BASELINE:-scripts/one-store.baseline}
current=$(find "$root" -name '*.swift' ! -path '*/Backend/Store/*' -exec awk '
  function flush() { if (caches) printf "%s", enc; caches = 0; enc = "" }
  FNR == 1 { flush() }
  /cachesDirectory/ { caches = 1 }
  { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s) }
  /NSCache[<(]/ || (/LRUCache[<(]/ && !/struct LRUCache/) { print FILENAME "\t" s }
  /JSONEncoder\(\)/ { enc = enc FILENAME "\t" s "\n" }
  END { flush() }
' {} + | grep -v '^$' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Caches go through the shared Store (Backend/Store/): no new NSCache, LRUCache or JSON files in Caches. See docs/STORE.md."
  print -r -- "$new"; exit 1
fi
