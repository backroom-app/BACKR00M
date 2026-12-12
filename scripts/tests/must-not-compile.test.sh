#!/bin/zsh
here=${0:A:h}/..
command -v swift >/dev/null 2>&1 || exec $here/skip-step.sh "must-not-compile test: no swift, skipped"
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/Backroom/Core/Shared $t/Tests/MustNotCompile
cat > $t/Package.swift <<'P'
// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "T", targets: [
    .target(name: "BackroomCore", path: "Backroom/Core"),
    .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
])
P
print '@available(*, unavailable, message: "use b") func a() {}\nfunc b() {}' > $t/Backroom/Core/Shared/Unavailable.swift
print 'func use() { a() }' > $t/Tests/MustNotCompile/A.swift
print "A.swift\t'a()' is unavailable: use b" > $t/Tests/MustNotCompile/expected.tsv
run() { AMR_GUARD_ROOT=$t sh $here/must-not-compile.sh > $t/out 2>&1 }
run || { echo "FAIL: a snippet failing with its named error was refused:"; cat $t/out; exit 1; }
print 'func use() { b() }' > $t/Tests/MustNotCompile/A.swift
run && { echo "FAIL: a snippet that compiles was accepted"; exit 1; }
print 'func use() { c() }' > $t/Tests/MustNotCompile/A.swift
run && { echo "FAIL: a snippet failing with another error was accepted"; exit 1; }
print 'func use() { a() }' > $t/Tests/MustNotCompile/A.swift
print 'func use2() { a() }' > $t/Tests/MustNotCompile/B.swift
run && { echo "FAIL: a snippet with no row in expected.tsv was accepted"; exit 1; }
rm $t/Tests/MustNotCompile/B.swift
print 'func broken() -> Int { "x" }' > $t/Backroom/Core/Broken.swift
run && { echo "FAIL: an error outside the snippets was accepted"; exit 1; }
rm $t/Backroom/Core/Broken.swift
print -r -- '@available(*, unavailable, message: "use b") func a() {}
@available(*, unavailable, message: "use c") func b2() {}
func b() {}' > $t/Backroom/Core/Shared/Unavailable.swift
out=$(AMR_GUARD_ROOT=$t sh $here/must-not-compile.sh 2>&1) && { echo "FAIL: a shadow with no row was accepted"; exit 1 }
[[ $out == *b2* ]] || { echo "FAIL: the shadow with no row is not named: $out"; exit 1 }
print -r -- '@available(*, unavailable, message: "use b") func a() {}
func b() {}' > $t/Backroom/Core/Shared/Unavailable.swift
print "Gone.swift\t'gone' is unavailable\tdarwin" >> $t/Tests/MustNotCompile/expected.tsv
out=$(AMR_GUARD_ROOT=$t sh $here/must-not-compile.sh 2>&1) && { echo "FAIL: a darwin row whose file is missing was accepted"; exit 1 }
[[ $out == *Gone.swift* ]] || { echo "FAIL: the missing darwin file is not named: $out"; exit 1 }
sed -i.bak '/^Gone.swift/d' $t/Tests/MustNotCompile/expected.tsv && rm -f $t/Tests/MustNotCompile/expected.tsv.bak
print 'func useCore() { b() }' > $t/Tests/MustNotCompile/Core.swift
print "Core.swift\t'a()' is unavailable: use b\tcore" >> $t/Tests/MustNotCompile/expected.tsv
out=$(AMR_GUARD_ROOT=$t sh $here/must-not-compile.sh 2>&1) && { echo "FAIL: a core row whose snippet compiles on Linux was accepted"; exit 1 }
[[ $out == *Core.swift* ]] || { echo "FAIL: the compiling core snippet is not named: $out"; exit 1 }
print 'func useCore() { a() }' > $t/Tests/MustNotCompile/Core.swift
run || { echo "FAIL: a core row failing with its named error was refused:"; cat $t/out; exit 1; }
echo "must-not-compile: ok"
