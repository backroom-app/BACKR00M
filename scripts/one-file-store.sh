#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${ONE_FILE_STORE_BASELINE:-scripts/one-file-store.baseline}
current=$(find "$root" -name '*.swift' ! -path '*/Backend/Store/*' ! -path '*/Backend/SavedData/*' -exec awk '
  function flush() { if (documents) printf "%s", enc; documents = 0; enc = "" }
  FNR == 1 { flush() }
  /DatabaseStore\.folder|documentDirectory|AppDataRegistry\.write/ { documents = 1 }
  { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s) }
  /JSONEncoder\(\)|StableJSON\.encoder|JSONSerialization\.data\(/ { enc = enc FILENAME "\t" s "\n" }
  END { flush() }
' {} + | grep -v '^$' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Saved user data in Documents goes through SavedFile (Backend/SavedData/): no new JSON encoding next to a Documents write. See docs/STORE.md."
  print -r -- "$new"; exit 1
fi
