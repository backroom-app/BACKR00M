#!/bin/zsh
cd "${0:A:h}/.."
base=scripts/mcui-flags-errors.baseline
out=$(scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL 2>&1 | grep -v '^ ' | grep 'error:')
now=$(print -r -- "$out" | grep -c 'error:')
was=$(cat $base 2>/dev/null || echo 0)
if (( now > was )); then
  print -r -- "With Apple's code on, compile errors went up from $was to $now:"; print -r -- "$out"; exit 1
fi
(( now < was )) && print -r -- $now > $base
exit 0
