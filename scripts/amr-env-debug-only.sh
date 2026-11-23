#!/bin/bash
set -u
cd "$(dirname "$0")/.." || exit 1

hits=$(find AppleMusicReplica -name '*.swift' -print0 | xargs -0 awk '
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
    sub(/\/\/.*$/, "", line)
    if (line ~ /"AMR_[A-Z0-9_]+"/) {
      debug = 0; release = 0
      for (i = 1; i <= depth; i++) {
        if (st[i] == "D") debug = 1
        if (st[i] == "N") release = 1
      }
      if (!debug || release) printf "%s:%d: %s\n", FILENAME, FNR, $0
    }
  }
')

if [ -n "$hits" ]; then
  echo "AMR_* environment hooks read outside #if DEBUG (Release would carry them):"
  echo "$hits"
  exit 1
fi
echo "ok: every AMR_* environment hook is inside #if DEBUG"
