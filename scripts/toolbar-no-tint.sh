#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${TOOLBAR_NO_TINT_BASELINE:-scripts/toolbar-no-tint.baseline}
current=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' -exec awk '
  FNR == 1 { open = 0; depth = 0 }
  !open && /ToolbarItem|\.toolbar[ ]*[({]|confirmationDialog\(|\.alert\(|(^|[^A-Za-z])Button[ ]*[({]|struct [A-Za-z]*(Popover|Sheet)[A-Za-z]*[ ]*:[ ]*View/ { open = 1; depth = 0 }
  open {
    if ($0 !~ /\.tint\((\.white|nil)\)/ && $0 ~ /\.tint\(|foregroundStyle\(\.tint\)|\.accentColor([^A-Za-z]|$)|ModSettings\.accent([^A-Za-z]|$)|Palette\.pillIcon|themePink/) {
      s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s); print FILENAME "\t" s
    }
    line = $0
    n = gsub(/[({[]/, "&", line); m = gsub(/[])}]/, "&", line)
    depth += n - m
    if (depth <= 0) open = 0
  }
' {} + | grep -v '^$' | sort)
stacks=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' -exec awk '
  FNR == 1 { open = 0; depth = 0; pending = 0 }
  pending { pending = 0; if ($0 !~ /^[ \t]*\.tint\((nil|\.white)\)/) { print FILENAME "\tNavigationStack without .tint(nil) at line " start } }
  open {
    line = $0
    n = gsub(/[({[]/, "&", line); m = gsub(/[])}]/, "&", line)
    depth += n - m
    if (depth <= 0) { open = 0; pending = ($0 !~ /[}][ \t]*\.tint\((nil|\.white)\)/) }
    next
  }
  /NavigationStack[ ]*\{/ {
    line = $0
    n = gsub(/[({[]/, "&", line); m = gsub(/[])}]/, "&", line)
    depth = n - m; start = FNR
    if (depth <= 0) pending = ($0 !~ /[}][ \t]*\.tint\((nil|\.white)\)/); else open = 1
  }
' {} + | grep -v '^$' | sort)
texts=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' ! -name UniversalButton.swift -exec awk '
  /foregroundStyle\(.*(ModSettings\.(shared\.)?accent|accentColor|Palette\.pillIcon|themePink)/ {
    s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s); print FILENAME "\t" s
  }
' {} + | grep -v '^$' | sort)
pickers=$(find "$root" -name '*.swift' ! -path '*/Views/MCUI/*' -exec awk '
  function count(s,   a, b) { a = s; b = s; return gsub(/[({[]/, "", a) - gsub(/[])}]/, "", b) }
  function decide() {
    if (!fine) print FILENAME "\tmenu Picker without .tint(.white) or .settingsMenuPicker() at line " start
    tail = 0
  }
  FNR == 1 { if (tail) decide(); menu = 0; mdepth = 0; inpicker = 0; tail = 0 }
  tail {
    if ($0 ~ /^[ \t]*\./) {
      if ($0 ~ /\.pickerStyle\(\.(segmented|inline|navigationLink|palette|wheel)\)|\.tint\(\.white\)|\.settingsMenuPicker\(\)/) fine = 1
      next
    }
    decide()
  }
  inpicker {
    pdepth += count($0)
    if (pdepth <= 0) { inpicker = 0; tail = 1; fine = ($0 ~ /\.tint\(\.white\)|\.settingsMenuPicker\(\)|\.pickerStyle\(\.(segmented|inline|navigationLink|palette|wheel)\)/) }
    next
  }
  menu { mdepth += count($0); if (mdepth <= 0) menu = 0; next }
  /(^|[^A-Za-z])(Menu|TopBarMenu)[ ]*[({]/ { mdepth = count($0); if (mdepth > 0) menu = 1; next }
  /(^|[^A-Za-z.])Picker\(/ {
    start = FNR; pdepth = count($0)
    if (pdepth > 0) inpicker = 1; else { tail = 1; fine = 0 }
  }
  END { if (tail) decide() }
' {} + | grep -v '^$' | sort)
current=$(print -r -- "$current"$'\n'"$stacks"$'\n'"$texts"$'\n'"$pickers" | grep -v '^$' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "The accent color is only for toggles and the universal button fill: no accent text, no tinted toolbars or popups."
  print -r -- "$new"; exit 1
fi
