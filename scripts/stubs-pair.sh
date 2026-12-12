#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
fail=0
norm() { sed -E 's/-target [^ ]+//; /swift-compiler-version/d' $1 }
for module in Stubs/*.framework/Modules/*.swiftmodule(N/); do
  for kind in '' .private; do
    device=$module/arm64-apple-ios$kind.swiftinterface
    simulator=$module/arm64-apple-ios-simulator$kind.swiftinterface
    if [[ ! -f $device || ! -f $simulator ]]; then
      print -r -- "stubs-pair: ${module:h:h:t} lacks ${device:t} or ${simulator:t}; run Stubs/gen.sh on a Mac and commit both"
      fail=1; continue
    fi
    diff -q <(norm $device) <(norm $simulator) >/dev/null || {
      print -r -- "stubs-pair: ${simulator:t} of ${module:h:h:t} differs from ${device:t} beyond the target line; regenerate both with Stubs/gen.sh"
      fail=1
    }
  done
done
exit $fail
