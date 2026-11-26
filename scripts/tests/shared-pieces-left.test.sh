#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/scripts
for b in one-store one-file-store one-work one-state; do : > $t/scripts/$b.baseline; done
print "a\nb" > $t/scripts/one-work.baseline
print -- "- [ ] Shared cache, saves, threads and state: 2 old-style places left" > $t/TODO.md
AMR_GUARD_ROOT=$t zsh $here/shared-pieces-left.sh >/dev/null || { echo "FAIL: matching count rejected"; exit 1; }
print -- "- [x] Shared cache, saves, threads and state: 0 old-style places left" > $t/TODO.md
AMR_GUARD_ROOT=$t zsh $here/shared-pieces-left.sh >/dev/null && { echo "FAIL: done claim with 2 left accepted"; exit 1; }
: > $t/scripts/one-work.baseline
AMR_GUARD_ROOT=$t zsh $here/shared-pieces-left.sh >/dev/null || { echo "FAIL: done with 0 left rejected"; exit 1; }
echo "shared-pieces-left: ok"
