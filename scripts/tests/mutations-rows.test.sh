#!/bin/zsh
cd "${0:A:h}/../.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail=0
mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests $t/scripts
print -r -- 'func double(_ x: Int) -> Int { x * 2 }' > $t/Backroom/Core/Rules.swift
print -r -- 'struct RulesTests { let d = double(2) }' > $t/Tests/BackroomCoreTests/RulesTests.swift
print -r -- 'struct OtherTests { let n = 1 }' > $t/Tests/BackroomCoreTests/OtherTests.swift
check() { print -r -- "file	original	replacement	suite	why
$1" > $t/list.tsv; MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/list.tsv sh scripts/mutations-rows.sh 2>&1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x + 2	RulesTests	doubling") || { print -r -- "FAIL: a good row failed: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 5	x + 3	RulesTests	gone code") && { print "FAIL: a row whose text is gone passed"; fail=1 }
[[ $out == *"occurs 0 times"*"gone code"* ]] || { print -r -- "FAIL: a stale row is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x	y	RulesTests	too common") && { print "FAIL: a row whose text occurs twice passed"; fail=1 }
out=$(check "Backroom/Core/Gone.swift	a	b	RulesTests	moved file") && { print "FAIL: a row naming a missing file passed"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x + 2	NoSuchTests	renamed suite") && { print "FAIL: a row naming a missing suite passed"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x + 2	RulesTests	doubling
Backroom/Core/Rules.swift	x * 2	x + 2	RulesTests	doubling again") && { print "FAIL: a duplicate row passed"; fail=1 }
[[ $out == *"the same plant as row"* ]] || { print -r -- "FAIL: a duplicate row is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x * 2	RulesTests	no change") && { print "FAIL: a row that plants nothing passed"; fail=1 }
out=$(check "Tests/BackroomCoreTests/RulesTests.swift	double(2)	double(3)	RulesTests	plants into a test") && { print "FAIL: a row planting into a test file passed"; fail=1 }
[[ $out == *"not app code"* ]] || { print -r -- "FAIL: a plant into a test is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x + 2	RulesTests	 ") && { print "FAIL: a row with no why passed"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x + 2	OtherTests	wrong suite") && { print "FAIL: a row whose suite does not test the file passed"; fail=1 }
[[ $out == *"names nothing declared in"* ]] || { print -r -- "FAIL: an unrelated suite is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x * 3	RulesTests	a tuning number") && { print "FAIL: a row that only changes a number passed without a rule"; fail=1 }
[[ $out == *"only changes a number or a string"* ]] || { print -r -- "FAIL: a constant-only row is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x * 3	RulesTests	rule: doubling is a CLAUDE.md rule") || { print -r -- "FAIL: a constant row that names its rule failed: $out"; fail=1 }
sh scripts/mutations-rows.sh || { print "FAIL: the real list has a bad row"; fail=1 }
[[ $fail -eq 0 ]] && print "mutations-rows: ok"
exit $fail
