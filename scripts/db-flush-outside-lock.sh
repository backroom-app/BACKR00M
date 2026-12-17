#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
roots=("$@")
(( $#roots )) || roots=(Backroom/Backend Backroom/Core)
hits=$(find $roots -name '*.swift' -print0 | xargs -0 awk '
  FNR == 1 { depth = 0; inside = 0 }
  {
    line = $0
    if (!inside && line ~ /dbWriteLock\.withLock/) { inside = 1; depth = 0 }
    if (inside) {
      if (line ~ /flushBlocking/) print FILENAME ":" FNR ": " line
      n = gsub(/\{/, "{", line); m = gsub(/\}/, "}", line)
      depth += n - m
      if (depth <= 0 && (n > 0 || m > 0)) inside = 0
    }
  }')
if [[ -n "$hits" ]]; then
  print -r -- "Never wait for the disk lane while holding the database lock: the lane may be waiting for the same lock (tag saves and merges run there), and the app freezes. Release the lock, then call Work.io.flushBlocking()."
  print -r -- "$hits"; exit 1
fi
exit 0
