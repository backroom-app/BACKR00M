#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
root=${1:-Backroom}
shadows=Backroom/Core/Shared/Unavailable.swift
names=$(awk '/@available\(\*, unavailable/ { if (match($0, /\) *(func|typealias|var|let) [A-Za-z_][A-Za-z0-9_]*/)) line = substr($0, RSTART); else getline line; if (match(line, /(func|typealias|var|let) [A-Za-z_][A-Za-z0-9_]*/)) { s = substr(line, RSTART, RLENGTH); sub(/^[a-z]+ /, "", s); print s } }' $shadows 2>/dev/null | paste -sd'|' -)
[[ -n $names ]] || { print -r -- "release-only-names: no stopped names read from $shadows"; exit 1 }
hits=$(find "$root" -name '*.swift' ! -path '*/Core/Shared/Unavailable.swift' -exec awk -v names="$names" '
  FNR == 1 { depth = 0 }
  /^[ \t]*#if[ \t]+DEBUG[ \t]*$/ { st[++depth] = "D"; next }
  /^[ \t]*#if[ \t]+!DEBUG[ \t]*$/ { st[++depth] = "N"; next }
  /^[ \t]*#if/ { st[++depth] = "O"; next }
  /^[ \t]*#else[ \t]*$/ { if (depth > 0) { if (st[depth] == "D") st[depth] = "N"; else if (st[depth] == "N") st[depth] = "D" } next }
  /^[ \t]*#(elseif|elif)/ { if (depth > 0) st[depth] = "O"; next }
  /^[ \t]*#endif/ { if (depth > 0) depth--; next }
  {
    release = 0
    for (i = 1; i <= depth; i++) if (st[i] == "N") release = 1
    if (!release) next
    line = $0
    sub(/\/\/.*$/, "", line)
    if (line ~ ("(^|[^A-Za-z0-9_])(" names ")([^A-Za-z0-9_]|$)")) { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s); print FILENAME ":" FNR ": " s }
  }
' {} +)
[[ -z $hits ]] && exit 0
print -r -- "release-only-names: code that only Release builds compile uses a name Core/Shared/Unavailable.swift stops; CI builds Debug only, so nothing else would catch it:"
print -r -- "$hits"
exit 1
