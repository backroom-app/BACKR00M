#!/bin/zsh
cd "${0:A:h}/../.."
here=$PWD
fail=0
t=$(mktemp -d); trap 'rm -rf $t' EXIT
g() { git -C $t/$1 -c user.name=t -c user.email=t@t -c commit.gpgsign=false "${@:2}" >/dev/null 2>&1 }
repo() {
  mkdir -p $t/$1/Backroom && g $1 init -q
  print -r -- '/Backroom.xcodeproj/' > $t/$1/.gitignore
  print -r -- 'let x = 1' > $t/$1/Backroom/App.swift
  print -r -- 'targets:
  Backroom:
    sources:
      - path: Backroom' > $t/$1/project.yml
}
guard() { out=$(AMR_GUARD_ROOT=$t/$1 $here/scripts/project-files-in-git.sh 2>&1); }
repo clean && g clean add -A && g clean commit -qm start
guard clean || { print -r -- "FAIL: project-files-in-git refused a clean spec: $out"; fail=1 }
repo tracked && mkdir -p $t/tracked/Backroom.xcodeproj && print -r -- '// made' > $t/tracked/Backroom.xcodeproj/project.pbxproj
g tracked add -A && g tracked add -f Backroom.xcodeproj/project.pbxproj && g tracked commit -qm start
guard tracked
[[ $? -ne 0 && $out == *'is in git'* ]] || { print -r -- "FAIL: project-files-in-git passed a commit that tracks Backroom.xcodeproj: $out"; fail=1 }
repo unignored && print -r -- '/Package.resolved' > $t/unignored/.gitignore && g unignored add -A && g unignored commit -qm start
guard unignored
[[ $? -ne 0 && $out == *'do not ignore'* ]] || { print -r -- "FAIL: project-files-in-git passed a .gitignore that does not ignore Backroom.xcodeproj: $out"; fail=1 }
repo negated && print -r -- '/Backroom.xcodeproj/
!/Backroom.xcodeproj/' > $t/negated/.gitignore && g negated add -A && g negated commit -qm start
guard negated
[[ $? -ne 0 && $out == *'do not ignore'* ]] || { print -r -- "FAIL: project-files-in-git passed a .gitignore whose later line takes the ignore back: $out"; fail=1 }
repo gone && print -r -- '      - path: Gone' >> $t/gone/project.yml && g gone add -A && g gone commit -qm start
guard gone
[[ $? -ne 0 && $out == *Gone* ]] || { print -r -- "FAIL: project-files-in-git missed a project.yml path git does not have: $out"; fail=1 }
exit $fail
