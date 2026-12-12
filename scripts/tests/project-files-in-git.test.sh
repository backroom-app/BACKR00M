#!/bin/zsh
cd "${0:A:h}/../.."
here=$PWD
fail=0
t=$(mktemp -d); trap 'rm -rf $t' EXIT
scripts/project-files-in-git.sh 3e6906dc >/dev/null && { print "FAIL: project-files-in-git passed a commit that tracks Backroom.xcodeproj (3e6906dc)"; fail=1 }
g() { git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
g init -q
print -r -- 'Backroom.xcodeproj/' > $t/.gitignore
mkdir -p $t/Backroom && print -r -- 'let x = 1' > $t/Backroom/App.swift
print -r -- 'targets:
  Backroom:
    sources:
      - path: Backroom
      - path: Gone' > $t/project.yml
g add -A && g commit -qm start
out=$(AMR_GUARD_ROOT=$t $here/scripts/project-files-in-git.sh)
[[ $? -ne 0 && $out == *Gone* ]] || { print -r -- "FAIL: project-files-in-git missed a project.yml path git does not have: $out"; fail=1 }
perl -ni -e 'print unless /Gone/' $t/project.yml && g commit -qam fixed
AMR_GUARD_ROOT=$t $here/scripts/project-files-in-git.sh >/dev/null || { print "FAIL: project-files-in-git refused a clean spec"; fail=1 }
scripts/project-files-in-git.sh || fail=1
exit $fail
