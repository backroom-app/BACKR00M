#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
base="refs/heads/claude/build-dec14"
for wf in gate mutations; do
  f=.github/workflows/$wf.yml
  grep -qF "group: $wf-\${{ github.ref == '$base' && github.sha || github.ref }}" $f || { print -r -- "FAIL: $f does not group writer-branch runs by branch (build-dec14 keeps one group per commit), so every push on every branch runs in full and fills the job slots the IPA job needs"; fail=1 }
  grep -qF "cancel-in-progress: \${{ github.ref != '$base' }}" $f || { print -r -- "FAIL: $f does not let a newer push on a writer branch supersede the older run (build-dec14 runs are never cancelled)"; fail=1 }
done
grep -qE '^ +max-parallel: [12]$' .github/workflows/mutations.yml || { print -r -- "FAIL: the Mutations shards have no max-parallel of 1 or 2, so one push takes 3 job slots"; fail=1 }
grep -q 'cancel-in-progress: false' .github/workflows/ipa.yml || { print -r -- "FAIL: ipa.yml runs may be cancelled"; fail=1 }
(( fail )) || print -r -- "ok: writer-branch Gate and Mutations runs supersede each other and Mutations takes at most 2 slots"
exit $fail
