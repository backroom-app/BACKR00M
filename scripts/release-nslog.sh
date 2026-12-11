#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
root=${1:-Backroom}
baseline=${RELEASE_NSLOG_BASELINE:-scripts/release-nslog.baseline}
current=$(find "$root" -name '*.swift' \( -path '*/Backend/*' -o -path '*/Core/*' -o -path '*/App/*' -o -path '*/Views/*' \) \
  ! -path '*/Views/MCUI/*' ! -path '*/Views/Settings/Chroma/*' -exec awk '
  FNR == 1 { depth = 0 }
  /^[ \t]*#if[ \t]+DEBUG[ \t]*$/ { st[++depth] = "D"; next }
  /^[ \t]*#if[ \t]+!DEBUG[ \t]*$/ { st[++depth] = "N"; next }
  /^[ \t]*#if/ { st[++depth] = "O"; next }
  /^[ \t]*#else[ \t]*$/ {
    if (depth > 0) { if (st[depth] == "D") st[depth] = "N"; else if (st[depth] == "N") st[depth] = "D" }
    next
  }
  /^[ \t]*#(elseif|elif)/ { if (depth > 0) st[depth] = "O"; next }
  /^[ \t]*#endif/ { if (depth > 0) depth--; next }
  {
    line = $0
    sub(/^[ \t]*\/\/.*$/, "", line)
    if (line ~ /(^|[^A-Za-z0-9_.])NSLog[ \t]*\(/) {
      debug = 0; release = 0
      for (i = 1; i <= depth; i++) {
        if (st[i] == "D") debug = 1
        if (st[i] == "N") release = 1
      }
      if (!debug || release) { s = $0; gsub(/^[ \t]+|[ \t]+$/, "", s); print FILENAME "\t" s }
    }
  }
' {} + | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline" 2>/dev/null) <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "NSLog writes public text to the phone's log in Release builds. Put it inside #if DEBUG, or use Logger with privacy: .private for names, titles, paths and addresses:"
  print -r -- "$new"; exit 1
fi
print -r -- "ok: no new NSLog outside #if DEBUG in Backend, Core, App and Views"
