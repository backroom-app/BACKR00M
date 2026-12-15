#!/bin/sh
cd "$(dirname "$0")/../.." || exit 1
check=$PWD/scripts/split-check.py
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
cd "$tmpdir" || exit 1
git init -q . && git config user.email t@t && git config user.name t
cat > A.swift <<'SWIFT'
import UIKit
import SwiftUI

private let k = 1

final class Foo: NSObject {
    private(set) var a = 1
    private var b = "x { \(k) }"
    // note
    func one() {
        print("}")
    }

    @objc private func two() -> Int {
        return a
    }
    #if DEBUG
    func dbg() {}
    func dbg2() {}
    #endif
}
SWIFT
git add A.swift && git commit -qm base
cat > A.swift <<'SWIFT'
import UIKit

private let k = 1

final class Foo: NSObject {
    private(set) var a = 1
    var b = "x { \(k) }"
}
SWIFT
cat > A+Parts.swift <<'SWIFT'
import SwiftUI

extension Foo {
    // note
    func one() {
        print("}")
    }

    @objc func two() -> Int {
        return a
    }
    #if DEBUG
    func dbg() {}
    func dbg2() {}
    #endif
}
SWIFT
fail=0
out=$(python3 "$check" HEAD A.swift) || { echo "FAIL a pure move with widened access was refused:"; echo "$out"; fail=1; }
echo "$out" | grep -q 'access widened .*private var b' || { echo "FAIL the widened access is not printed"; fail=1; }
cp A+Parts.swift good
plant() {
  cp good A+Parts.swift
  python3 - "$1" "$2" <<'PY'
import sys
p = "A+Parts.swift"; s = open(p).read()
assert sys.argv[1] in s, sys.argv[1]
open(p, "w").write(s.replace(sys.argv[1], sys.argv[2], 1))
PY
  python3 "$check" HEAD A.swift >/dev/null && { echo "FAIL the check misses: $3"; fail=1; }
}
plant 'return a' 'return a + 0' 'a changed body'
plant 'func one()' 'func uno()' 'a renamed function'
plant '    #if DEBUG' '    #if !DEBUG' 'a changed #if'
plant '    func dbg2() {}
    #endif' '    #endif
    func dbg2() {}' 'a member moved out of its #if'
plant 'extension Foo {' 'extension Foo: Equatable {' 'a new conformance on the wrapper'
plant 'import SwiftUI' 'import AVFoundation' 'an import the old file did not have'
plant '    // note
' '' 'a dropped comment'
plant '        print("}")
    }' '        print("}")
    }

    func three() {}' 'an added member'
plant '@objc func two()' '@objc public func two()' 'access changed to something other than internal'
cp good A+Parts.swift
rm A+Parts.swift
python3 "$check" HEAD A.swift >/dev/null && { echo "FAIL the check misses members left out of every file"; fail=1; }
exit $fail
