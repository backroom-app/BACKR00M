#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
todo=${SHARED_PIECES_TODO:-TODO.md}
left=0
for b in one-store one-file-store one-work one-state; do
  n=$(grep -c . scripts/$b.baseline 2>/dev/null)
  (( left += ${n:-0} ))
done
if (( left == 0 )); then want='- [x] Shared cache, saves, threads and state: 0 old-style places left'
else want="- [ ] Shared cache, saves, threads and state: $left old-style places left"; fi
grep -q -x -F -- "$want" "$todo" && exit 0
print -r -- "shared-pieces-left: TODO.md must say exactly this line (sum of the one-store, one-file-store, one-work and one-state baselines), so nobody calls the shared pieces done while old-style places remain:"
print -r -- "  $want"
exit 1
