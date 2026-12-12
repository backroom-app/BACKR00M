#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
todo=${SHARED_PIECES_TODO:-TODO.md}
tools=(app-typecheck core-package swift-parse tdd-check mutations-rows scoreboard must-not-compile must-not-compile-ios core-release)

lines() { grep -hvE '^[[:space:]]*(#|$)' scripts/gate/*.txt 2>/dev/null | grep -oE 'scripts/[^ ]+' | sort -u }

guards=0
for s in $(lines | grep -v '^scripts/tests/'); do
  (( ${tools[(Ie)${${s:t}%.*}]} )) || (( guards++ ))
done

baselines=0 entries=0
for b in scripts/*.baseline(N); do
  (( baselines++ ))
  (( entries += $(grep -c . $b) ))
done

rules=$(sed -n '/^custom_rules:/,$p' .swiftlint.yml 2>/dev/null | grep -cE '^  [a-z_]+:')
lintbase=$(grep -o '"ruleIdentifier"' .swiftlint-baseline.json 2>/dev/null | wc -l | tr -d ' ')

greptests=0
for t in $(lines | grep '^scripts/tests/.*\.test\.sh$') scripts/tests/lib/*.sh(N); do
  [[ -f $t ]] && grep -qE '\b(grep|rg|awk|sed|perl)\b' $t && grep -qE 'Backroom|\$app\b|\$root\b' $t && (( greptests++ ))
done

rows=$(grep -cE '^\| ' CLAUDE.md 2>/dev/null)
(( rows > 0 )) && (( rows -= 1 ))

shared=0
for b in one-store one-file-store one-work one-state; do
  n=$(grep -c . scripts/$b.baseline 2>/dev/null)
  (( shared += ${n:-0} ))
done

print "guard scripts in the step lists: $guards"
print "baseline files: $baselines, entries: $entries"
print "custom SwiftLint rules: ${rules:-0}, lint-baseline entries: ${lintbase:-0}"
print "tests that read app source as text: $greptests"
print "CLAUDE.md rule rows: $rows"
print "shared cache, saves, threads and state places left: $shared"

if (( shared == 0 )); then want='- [x] Shared cache, saves, threads and state: 0 old-style places left'
else want="- [ ] Shared cache, saves, threads and state: $shared old-style places left"; fi
grep -q -x -F -- "$want" "$todo" && exit 0
print -r -- "scoreboard: TODO.md must say exactly this line (sum of the one-store, one-file-store, one-work and one-state baselines), so nobody calls the shared pieces done while old-style places remain:"
print -r -- "  $want"
exit 1
