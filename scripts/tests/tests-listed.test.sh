#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/scripts/tests $t/scripts/gate
print -r -- 'exit 0' > $t/scripts/tests/a.test.sh
print -r -- 'exit 0' > $t/scripts/tests/b.test.sh
print -l -- scripts/tests/a.test.sh "zsh scripts/tests/b.test.sh" > $t/scripts/gate/portable.txt
AMR_GUARD_ROOT=$t zsh $here/tests-listed.sh >/dev/null || { echo "FAIL: listed tests were refused"; exit 1 }
print -r -- 'exit 0' > $t/scripts/tests/c.test.sh
out=$(AMR_GUARD_ROOT=$t zsh $here/tests-listed.sh) && { echo "FAIL: a test in no step list passed"; exit 1 }
[[ $out == *scripts/tests/c.test.sh* ]] || { echo "FAIL: the unlisted test is not named: $out"; exit 1 }
zsh $here/tests-listed.sh || { echo "FAIL: the real step lists leave a test unlisted"; exit 1 }
echo "tests-listed: ok"
