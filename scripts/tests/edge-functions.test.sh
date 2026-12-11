#!/bin/zsh
cd "${0:A:h}/../.."
deno=${DENO:-$(command -v deno 2>/dev/null)}
[[ -z $deno && -x $HOME/.deno/bin/deno ]] && deno=$HOME/.deno/bin/deno
[[ -n $deno ]] || { scripts/skip-step.sh "edge functions: skipped, deno not installed"; exit }
fail=0
for f in supabase/functions/*/index.ts; do
  out=$($deno check --no-lock --quiet $f 2>&1) || { print -r -- "edge functions: $f does not type-check:"; print -r -- "$out" | tail -15; fail=1 }
done
tests=(supabase/functions/**/*.test.ts(N))
if (( ${#tests} )); then
  tmpdir=$(mktemp -d)
  out=$($deno test --no-lock --quiet --allow-run=python3 --allow-read=$tmpdir --allow-write=$tmpdir $tests -- $tmpdir 2>&1) || { print -r -- "edge functions: tests fail:"; print -r -- "$out" | tail -25; fail=1 }
  rm -rf $tmpdir
fi
exit $fail
