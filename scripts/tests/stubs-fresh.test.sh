#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
m=$t/Stubs/Fake.framework/Modules/Fake.swiftmodule
mkdir -p $m
print -r -- 'public func f() -> Int' > $m/arm64-apple-ios.swiftinterface
same=$t/same.sh; print -r -- 'print -r -- "public func f() -> Int" > $1/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios.swiftinterface' > $same
other=$t/other.sh; print -r -- 'print -r -- "public func f() -> Int64" > $1/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios.swiftinterface' > $other
extra=$t/extra.sh; print -r -- 'print -r -- "public func g()" > $1/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios-simulator.swiftinterface' > $extra
broken=$t/broken.sh; print -r -- 'exit 3' > $broken
AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$same zsh $here/stubs-fresh.sh >/dev/null || { echo "FAIL: stubs equal to the generator's output were refused"; exit 1 }
out=$(AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$other zsh $here/stubs-fresh.sh) && { echo "FAIL: a stub that differs from the generator's output passed"; exit 1 }
[[ $out == *'+public func f() -> Int64'* && $out == *'a/Stubs/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios.swiftinterface'* ]] || { echo "FAIL: the patch does not show the change: $out"; exit 1 }
patch=${${out#*----- stubs patch -----$'\n'}%$'\n'----- end stubs patch -----*}
(cd $t && git init -q && print -r -- "$patch" | git apply) || { echo "FAIL: the printed patch does not apply"; exit 1 }
AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$other zsh $here/stubs-fresh.sh >/dev/null || { echo "FAIL: the stubs still differ after applying the printed patch"; exit 1 }
out=$(AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$extra zsh $here/stubs-fresh.sh) && { echo "FAIL: a stub the generator makes but git lacks passed"; exit 1 }
[[ $out == *'b/Stubs/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios-simulator.swiftinterface'* ]] || { echo "FAIL: the missing stub is not in the patch: $out"; exit 1 }
print -r -- 'public func old()' > $m/arm64-apple-ios.private.swiftinterface
out=$(AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$other zsh $here/stubs-fresh.sh) && { echo "FAIL: a committed stub the generator no longer makes passed"; exit 1 }
[[ $out == *'a/Stubs/Fake.framework/Modules/Fake.swiftmodule/arm64-apple-ios.private.swiftinterface'* ]] || { echo "FAIL: the stale stub is not in the patch: $out"; exit 1 }
patch=${${out#*----- stubs patch -----$'\n'}%$'\n'----- end stubs patch -----*}
(cd $t && print -r -- "$patch" | git apply) || { echo "FAIL: the patch removing the stale stub does not apply"; exit 1 }
[[ ! -f $m/arm64-apple-ios.private.swiftinterface ]] || { echo "FAIL: the stale stub is still there after the patch"; exit 1 }
AMR_GUARD_ROOT=$t AMR_STUBS_GEN=$broken zsh $here/stubs-fresh.sh >/dev/null && { echo "FAIL: a failing generator passed"; exit 1 }
echo "stubs-fresh: ok"
