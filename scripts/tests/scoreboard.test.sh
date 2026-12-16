#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/scripts/gate $t/scripts/tests
for b in one-store one-file-store one-work one-state; do : > $t/scripts/$b.baseline; done
print "a\nb" > $t/scripts/one-work.baseline
print "x" > $t/scripts/other.baseline
print "scripts/one-x.sh\nscripts/core-package.sh\nscripts/tests/a.test.sh\nscripts/tests/b.test.sh" > $t/scripts/gate/portable.txt
print 'grep -q foo Backroom/X.swift' > $t/scripts/tests/a.test.sh
print 'swift test' > $t/scripts/tests/b.test.sh
print -r -- 'awk "/x/" $app/Core/X.swift' >> $t/scripts/tests/b.test.sh
mkdir -p $t/scripts/tests/lib
print -r -- 'awk "/y/" $app/Backend/Y.swift > $dir/real.swift' > $t/scripts/tests/lib/harness.sh
print -r -- 'fixture() { cp a b; }' > $t/scripts/tests/lib/plain.sh
print "custom_rules:\n  one_a:\n    regex: x\n  one_b:\n    regex: y" > $t/.swiftlint.yml
print '[{"violation": {"ruleIdentifier": "one_a"}}, {"violation": {"ruleIdentifier": "one_b"}}]' > $t/.swiftlint-baseline.json
print "| Rule | Enforced by |\n|---|---|\n| a | b |\n| c | d |" > $t/CLAUDE.md
print -- "- [ ] Shared cache, saves, threads and state: 2 old-style places left" > $t/TODO.md
out=$(AMR_GUARD_ROOT=$t zsh $here/scoreboard.sh)
for want in "guard scripts in the step lists: 1" "baseline files: 5, entries: 3" "custom SwiftLint rules: 2, lint-baseline entries: 2" "tests that read app source as text: 3" "CLAUDE.md rule rows: 2" "shared cache, saves, threads and state places left: 2"; do
  print -r -- "$out" | grep -qxF -- "$want" || { echo "FAIL: missing '$want' in:"; print -r -- "$out"; exit 1; }
done
AMR_GUARD_ROOT=$t zsh $here/scoreboard.sh >/dev/null || { echo "FAIL: matching count rejected"; exit 1; }
print -- "- [x] Shared cache, saves, threads and state: 0 old-style places left" > $t/TODO.md
AMR_GUARD_ROOT=$t zsh $here/scoreboard.sh >/dev/null && { echo "FAIL: done claim with 2 left accepted"; exit 1; }
: > $t/scripts/one-work.baseline
AMR_GUARD_ROOT=$t zsh $here/scoreboard.sh >/dev/null || { echo "FAIL: done with 0 left rejected"; exit 1; }
echo "scoreboard: ok"
