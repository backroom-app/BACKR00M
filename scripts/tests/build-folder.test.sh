#!/bin/zsh
cd "${0:A:h}/../.."
script=scripts/sign-install.sh
choice=$(awk 'index($0, "if [ \"${AMR_OPTIMIZE:-0}\" = \"1\" ]; then") == 1 { on = 1 } on { print } on && $0 == "fi" { exit }' $script)
[[ -n $choice ]] || { echo "FAIL sign-install.sh no longer picks its build folder from AMR_OPTIMIZE"; exit 1 }
fail=0
folder() {
  env -i HOME=/home/owner "$@" bash -c "set -euo pipefail; $choice"$'\n''echo "$DD"'
}
plain=/home/owner/Library/Developer/Xcode/DerivedData/amr-build
expect() {
  local want=$1 why=$2; shift 2
  local got=$(folder "$@")
  [[ $got == $want ]] || { echo "FAIL $why: got '$got', want '$want'"; fail=1 }
}
expect $plain "a plain build uses the usual folder"
expect $plain-opt "an optimized build uses its own folder" AMR_OPTIMIZE=1
expect /x/amr-build-clean "a plain build in a named folder uses that folder" AMR_DD=/x/amr-build-clean
expect /x/amr-build-clean-opt "an optimized build in a named folder (install-commit.sh) never shares it with plain builds" AMR_OPTIMIZE=1 AMR_DD=/x/amr-build-clean
grep -q 'AMR_DD=' scripts/install-commit.sh || { echo "FAIL install-commit.sh no longer names its own build folder"; fail=1 }
[[ $fail -eq 0 ]] && echo "ok: build folder"
exit $fail
