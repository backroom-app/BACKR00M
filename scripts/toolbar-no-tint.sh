#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-AppleMusicReplica}
baseline=scripts/toolbar-no-tint.baseline
current=$(find "$root" -name '*.swift' -exec awk '
  FNR == 1 { open = 0; depth = 0 }
  !open && /ToolbarItem|\.toolbar[ ]*[({]|confirmationDialog\(|\.alert\(/ { open = 1; depth = 0 }
  open {
    if ($0 ~ /\.tint\(|foregroundStyle\(\.tint\)|\.accentColor([^A-Za-z]|$)|ModSettings\.accent([^A-Za-z]|$)|Palette\.pillIcon|themePink/) {
      s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s); print FILENAME "\t" s
    }
    line = $0
    n = gsub(/[({[]/, "&", line); m = gsub(/[])}]/, "&", line)
    depth += n - m
    if (depth <= 0) open = 0
  }
' {} + | grep -v '^$' | sort)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Toolbars and confirmation popups use the system color: remove the tint."
  print -r -- "$new"; exit 1
fi
