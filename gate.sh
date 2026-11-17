#!/bin/sh
cd "$(dirname "$0")" || exit 1
fail=0
never_grow_past() {
  n=$(git grep -E "$2" -- '*.swift' ':(exclude)reverse' ':(exclude)build' ':(exclude)Packages' ':(exclude)scripts' | wc -l | tr -d ' ')
  if [ "$n" -gt "$1" ]; then
    echo "BANNED: $3 ($n, limit $1). $4"
    git grep -nE "$2" -- '*.swift' ':(exclude)reverse' ':(exclude)build' ':(exclude)Packages' ':(exclude)scripts' | tail -3
    fail=1
  elif [ "$n" -lt "$1" ]; then
    echo "note: $3 dropped to $n; lower its limit in gate.sh to $n."
  fi
}
never_grow_past 156 'asyncAfter' 'delayed main-queue call' 'Waiting for time hides a timing bug. Drive it from the real event (animation completion, layout, state change).'
never_grow_past 6 'scheduledTimer|Timer\(timeInterval' 'timer' 'Use the event that actually changes, not polling.'
never_grow_past 4 '\.(alpha|opacity) *= *0([^.0-9]|$)' 'hiding a view by alpha/opacity 0' 'Hiding a glitch is not fixing it. Find why it shows.'
exit $fail
