#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
missing=$(python3 scripts/tests/needs-swiftc/scan.py scripts/tests/*.test.sh)
[[ -z $missing ]] || { print -r -- "FAIL: these tests compile Swift but do not start with '. scripts/tests/lib/needs-swiftc.sh' (they fail instead of SKIP (no compiler) where there is no swiftc):"; print -r -- "$missing" | sed 's/^/  /'; fail=1 }
printf '%s\n' '#!/bin/zsh' 'swiftc -o x y.swift || exit 1' > $tmpdir/probe.test.sh
[[ -n $(python3 scripts/tests/needs-swiftc/scan.py $tmpdir/probe.test.sh) ]] || { print -r -- "FAIL: the scan missed a test that runs swiftc"; fail=1 }
printf '%s\n' '#!/bin/zsh' '  "print x > Views/ZZProbe.swift"' 'echo "swiftc is a word here"' > $tmpdir/text.test.sh
[[ -z $(python3 scripts/tests/needs-swiftc/scan.py $tmpdir/text.test.sh) ]] || { print -r -- "FAIL: the scan counted a quoted line as a swiftc call"; fail=1 }
mkdir -p $tmpdir/bin
for t in sh zsh git cp mktemp rm cat dirname basename grep sed awk mkdir env python3 tr head; do
  p=$(PATH=/usr/bin:/bin:/usr/local/bin command -v $t) && ln -s $p $tmpdir/bin/$t
done
out=$(env -u CI PATH=$tmpdir/bin zsh scripts/tests/catalog-identity.test.sh 2>&1); code=$?
[[ $code == 0 && $out == *"SKIP (no compiler)"* ]] || { print -r -- "FAIL: with no swiftc a Swift test should print SKIP (no compiler) and pass, got exit $code: ${${out//command not found:/missing command}[1,200]}"; fail=1 }
out=$(CI=true PATH=$tmpdir/bin zsh scripts/tests/catalog-identity.test.sh 2>&1) && { print -r -- "FAIL: in CI a missing swiftc must fail the step"; fail=1 }
(( fail )) || print -r -- "ok: Swift tests SKIP (no compiler) without swiftc, and fail in CI"
exit $fail
