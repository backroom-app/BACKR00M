#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
fail=0
for t in scripts/tests/*.test.sh(N); do
  awk -v p=$t '{ if ($NF == p) found = 1 } END { exit !found }' scripts/gate/*.txt 2>/dev/null && continue
  print -r -- "tests-listed: $t is in no gate step list (scripts/gate/*.txt), so it never runs"
  fail=1
done
exit $fail
