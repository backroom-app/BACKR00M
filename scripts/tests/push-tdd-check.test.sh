#!/bin/zsh
cd "${0:A:h}/../.."
top=$PWD
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
export TMPDIR=$tmpdir
fail=0
hook=$top/scripts/hooks/push-tdd-check.py
[[ -f $hook ]] || { print -r -- "FAIL: scripts/hooks/push-tdd-check.py is missing, so a push whose commits fail the test-first check goes out"; exit 1 }
grep -q 'scripts/hooks/push-tdd-check.py' .claude/settings.json || { print -r -- "FAIL: .claude/settings.json does not run push-tdd-check.py before Bash"; fail=1 }

export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
git init -q --bare -b main $tmpdir/origin.git
repo=$tmpdir/work
git init -q -b main $repo
git -C $repo remote add origin $tmpdir/origin.git
mkdir -p $repo/scripts/tests $repo/scripts/gate
cp scripts/tdd-check.sh scripts/tdd-hash.sh $repo/scripts/
print -r -- 'scripts/tests/x.test.sh' > $repo/scripts/gate/portable.txt
print -r -- $'#!/bin/zsh\ntrue\ntrue\nexit 0' > $repo/scripts/tests/x.test.sh
print -r -- '.tdd/' > $repo/.gitignore
git -C $repo add -A && git -C $repo commit -qm base && git -C $repo push -q origin main 2>/dev/null

run() {
  python3 -c 'import json,sys; print(json.dumps({"cwd":sys.argv[2],"tool_input":{"command":sys.argv[1]}}))' "$1" "$2" | python3 $hook 2>$tmpdir/err >/dev/null
}

print -r -- $'#!/bin/zsh\ntrue\nexit 0' > $repo/scripts/tests/x.test.sh
git -C $repo commit -qam 'drop a check'
bad=$(git -C $repo rev-parse --short HEAD)
run "git push origin main" $repo; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: a push of a commit that removes a test line with no Test-edit was let through (exit $code)"; fail=1 }
grep -q "$bad" $tmpdir/err || { print -r -- "FAIL: the refusal does not name commit $bad: $(head -3 $tmpdir/err)"; fail=1 }
[[ $(git -C $tmpdir/origin.git rev-parse main) != $(git -C $repo rev-parse HEAD) ]] || { print -r -- "FAIL: the bad commit reached origin"; fail=1 }

run "cd /tmp && git -C $repo push -u origin main" /; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: the git -C <dir> push spelling was not checked (exit $code)"; fail=1 }

run "zsh scripts/notes-check.sh; git push origin HEAD:main" $repo; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: a push after ; in a chain was not checked (exit $code)"; fail=1 }

badfull=$(git -C $repo rev-parse HEAD)
AMR_TDD_ASK="echo AMR_TDD_GREEN=$badfull" run "git push origin main" $repo; code=$?
[[ $code -eq 0 ]] || { print -r -- "FAIL: a commit GitHub lists as green (a landed branch's tip) is checked again from the remote head and refused (exit $code): $(head -3 $tmpdir/err)"; fail=1 }
nogh=$tmpdir/nogh; mkdir -p $nogh
for d in $path; do for f in $d/*(N-*); do [[ ${f:t} == gh || -e $nogh/${f:t} ]] || ln -s $f $nogh/${f:t}; done; done
GH_TOKEN= PATH=$nogh AMR_TDD_ASK="echo AMR_TDD_GREEN=$badfull" run "git push origin main" $repo; code=$?
[[ $code -eq 0 ]] || { print -r -- "FAIL: on a machine without the gh tool (and no GH_TOKEN), the green commits GitHub lists were dropped and a landed branch's tip was refused (exit $code): $(head -3 $tmpdir/err)"; fail=1 }
AMR_TDD_ASK="false" run "git push origin main" $repo; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: when GitHub cannot be asked, the check from the remote head alone was skipped (exit $code)"; fail=1 }

git -C $repo commit -q --amend -m $'drop a check\n\nTest-edit: scripts/tests/x.test.sh, the check was a duplicate'
run "git push origin main" $repo; code=$?
[[ $code -eq 0 ]] || { print -r -- "FAIL: a push whose commit names its test edit was refused (exit $code): $(head -3 $tmpdir/err)"; fail=1 }

git -C $repo reset -q --hard HEAD~1
print -r -- $'#!/bin/zsh\ntrue\nexit 0' > $repo/scripts/tests/x.test.sh
git -C $repo commit -qam 'drop a check again'
git -C $repo checkout -q -b topic
run "git status && git push -u origin topic" $repo; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: a new branch not on the remote was not checked from its merge-base with the default branch (exit $code)"; fail=1 }
git -C $repo checkout -q main

rm -rf $repo/.tdd
run "git status && ls" $repo; code=$?
[[ $code -eq 0 ]] || { print -r -- "FAIL: a command that is not a push was refused (exit $code)"; fail=1 }
run "git log --grep='git push' -1" $repo; code=$?
[[ $code -eq 0 ]] || { print -r -- "FAIL: a git log naming push in its text was refused (exit $code)"; fail=1 }
[[ ! -e $repo/.tdd/range ]] || { print -r -- "FAIL: a command that is not a push ran the test-first check"; fail=1 }

git -C $repo remote set-url origin $tmpdir/gone.git
run "git push origin main" $repo; code=$?
[[ $code -eq 2 ]] || { print -r -- "FAIL: a push to a remote that cannot be reached was let through unchecked (exit $code)"; fail=1 }
grep -qi 'reach' $tmpdir/err || { print -r -- "FAIL: the refusal for an unreachable remote does not say so: $(head -3 $tmpdir/err)"; fail=1 }

exit $fail
