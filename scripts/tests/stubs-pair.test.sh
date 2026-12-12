#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
m=$t/Stubs/Fake.framework/Modules/Fake.swiftmodule
mkdir -p $m
stub() { print -r -- "// swift-module-flags: -target $1 -module-name Fake
public func f() -> Int$2" }
for kind in '' .private; do stub arm64-apple-ios26.0 > $m/arm64-apple-ios$kind.swiftinterface; done
out=$(AMR_GUARD_ROOT=$t zsh $here/stubs-pair.sh) && { echo "FAIL: a module with no simulator slice passed"; exit 1 }
[[ $out == *Fake* ]] || { echo "FAIL: the module without a simulator slice is not named: $out"; exit 1 }
for kind in '' .private; do stub arm64-apple-ios26.0-simulator > $m/arm64-apple-ios-simulator$kind.swiftinterface; done
AMR_GUARD_ROOT=$t zsh $here/stubs-pair.sh >/dev/null || { echo "FAIL: matching slices were refused"; exit 1 }
stub arm64-apple-ios26.0-simulator ' { 1 }' > $m/arm64-apple-ios-simulator.swiftinterface
AMR_GUARD_ROOT=$t zsh $here/stubs-pair.sh >/dev/null && { echo "FAIL: a simulator slice that differs from the device one passed"; exit 1 }
zsh $here/stubs-pair.sh || { echo "FAIL: the committed stubs are not paired"; exit 1 }
echo "stubs-pair: ok"
