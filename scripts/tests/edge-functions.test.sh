#!/bin/zsh
cd "${0:A:h}/../.."
deno=${DENO:-$(command -v deno 2>/dev/null)}
[[ -z $deno && -x $HOME/.deno/bin/deno ]] && deno=$HOME/.deno/bin/deno
[[ -n $deno ]] || { print -r -- "edge functions: skipped, deno not installed"; exit 0 }
fail=0
for f in supabase/functions/*/index.ts; do
  out=$($deno check --no-lock --quiet $f 2>&1) || { print -r -- "edge functions: $f does not type-check:"; print -r -- "$out" | tail -15; fail=1 }
done
tests=(supabase/functions/**/*.test.ts(N))
if (( ${#tests} )); then
  out=$($deno test --no-lock --quiet $tests 2>&1) || { print -r -- "edge functions: tests fail:"; print -r -- "$out" | tail -25; fail=1 }
fi
exit $fail
