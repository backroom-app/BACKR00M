#!/bin/zsh
cd "${0:A:h}/.."
fail=0
n=0
while IFS=$'\t' read -r want payload; do
  [[ -n $want ]] || continue
  n=$((n + 1))
  out=$(print -r -- "$payload" | python3 hooks/mcui-no-shell-writes.py)
  [[ $? -eq 0 ]] || { print -r -- "hook crashed on case $n: $payload"; fail=1; continue }
  got=allow
  [[ $out == *'"permissionDecision": "deny"'* ]] && got=deny
  [[ $got == $want ]] || { print -r -- "case $n: expected $want, got $got: $payload"; fail=1 }
done < tests/mcui-no-shell-writes/cases.tsv
(( n > 0 )) || { print -r -- "no cases read"; fail=1 }
(( fail )) || print -r -- "ok mcui-no-shell-writes: $n cases"
exit $fail
