#!/bin/zsh
cd "${0:A:h}/../.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail=0
mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests $t/scripts
print -r -- 'func double(_ x: Int) -> Int { x * 2 }' > $t/Backroom/Core/Rules.swift
print -r -- 'struct RulesTests {}' > $t/Tests/BackroomCoreTests/RulesTests.swift
check() { print -r -- "file	original	replacement	suite	why
$1" > $t/list.tsv; MUTATIONS_ROOT=$t MUTATIONS_LIST=$t/list.tsv sh scripts/mutations-rows.sh 2>&1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x * 3	RulesTests	doubling") || { print -r -- "FAIL: a good row failed: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 5	x * 3	RulesTests	gone code") && { print "FAIL: a row whose text is gone passed"; fail=1 }
[[ $out == *"occurs 0 times"*"gone code"* ]] || { print -r -- "FAIL: a stale row is not named: $out"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x	y	RulesTests	too common") && { print "FAIL: a row whose text occurs twice passed"; fail=1 }
out=$(check "Backroom/Core/Gone.swift	a	b	RulesTests	moved file") && { print "FAIL: a row naming a missing file passed"; fail=1 }
out=$(check "Backroom/Core/Rules.swift	x * 2	x * 3	NoSuchTests	renamed suite") && { print "FAIL: a row naming a missing suite passed"; fail=1 }
sh scripts/mutations-rows.sh || { print "FAIL: the real list has a stale row"; fail=1 }
[[ $fail -eq 0 ]] && print "mutations-rows: ok"
exit $fail
