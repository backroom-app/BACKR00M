#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/Backroom/Core/Shared $t/Backroom/Views
print -r -- '@available(*, unavailable, message: "no")
func NSLog(_ format: String, _ args: CVarArg...) {}
@available(*, unavailable, message: "no")
typealias NSLock = Foundation.NSLock' > $t/Backroom/Core/Shared/Unavailable.swift
print -r -- 'func a() { NSLog("x") }
#if DEBUG
func b() { NSLog("x") }
#endif
#if canImport(UIKit)
func c() { let l = NSLock() }
#endif' > $t/Backroom/Views/Fine.swift
AMR_GUARD_ROOT=$t zsh $here/release-only-names.sh >/dev/null || { echo "FAIL: code that Debug builds compile was flagged"; exit 1 }
print -r -- '#if DEBUG
func d() { print(1) }
#else
func d() { NSLog("x") }
#endif' > $t/Backroom/Views/Else.swift
out=$(AMR_GUARD_ROOT=$t zsh $here/release-only-names.sh) && { echo "FAIL: a stopped name in the #else of #if DEBUG passed"; exit 1 }
[[ $out == *Else.swift:4* ]] || { echo "FAIL: the line is not named: $out"; exit 1 }
rm $t/Backroom/Views/Else.swift
print -r -- '#if !DEBUG
let e = NSLock()
#endif' > $t/Backroom/Views/NotDebug.swift
AMR_GUARD_ROOT=$t zsh $here/release-only-names.sh >/dev/null && { echo "FAIL: a stopped name under #if !DEBUG passed"; exit 1 }
rm $t/Backroom/Views/NotDebug.swift
print -r -- '#if !DEBUG
let f = NSLockish()
// NSLock in a comment
#endif' > $t/Backroom/Views/Near.swift
AMR_GUARD_ROOT=$t zsh $here/release-only-names.sh >/dev/null || { echo "FAIL: a longer name or a comment was flagged"; exit 1 }
zsh $here/release-only-names.sh || { echo "FAIL: the app has a stopped name in Release-only code"; exit 1 }
echo "release-only-names: ok"
