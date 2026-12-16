#!/bin/zsh
root=${0:A:h}/../..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
fail=0
g() { git -C $t/repo -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" >/dev/null 2>&1 }
fresh() {
  rm -rf $t/repo
  mkdir -p $t/repo/Backroom $t/repo/scripts
  git -C $root show HEAD:.gitignore > $t/repo/.gitignore
  print -r -- 'let x = 1' > $t/repo/Backroom/App.swift
  cp $root/scripts/build-label.sh $t/repo/scripts/
  for f in ${(f)"$(git -C $root ls-tree -r --name-only HEAD -- Backroom.xcodeproj)"}; do
    mkdir -p $t/repo/${f:h}
    git -C $root show HEAD:$f > $t/repo/$f
  done
  g init -q && g add -A && g commit -qm start
  short=$(git -C $t/repo rev-parse --short HEAD)
}
label() { sh $t/repo/scripts/build-label.sh $t/repo }
expect() {
  local want=$1 what=$2 got=$(label)
  [[ $got == $want ]] && print -r -- "ok: $what" || { print -r -- "FAIL: $what: the label is $got, not $want"; fail=1 }
}
fresh
expect $short "a clean copy is labelled with its commit"
print -r -- 'let x = 2' > $t/repo/Backroom/App.swift
expect "$short+dirty" "a changed tracked file marks the label dirty"
fresh
print -r -- 'let y = 1' > $t/repo/Backroom/New.swift
expect "$short+dirty" "a Swift file under Backroom that git does not have marks the label dirty"
fresh
print -r -- notes > $t/repo/notes.txt
expect $short "a stray file outside Backroom and docs/legal leaves the label clean"
fresh
mkdir -p $t/repo/Backroom.xcodeproj/xcshareddata/xcschemes
print -r -- '// regenerated' > $t/repo/Backroom.xcodeproj/project.pbxproj
print -r -- '<Scheme/>' > $t/repo/Backroom.xcodeproj/xcshareddata/xcschemes/Backroom.xcscheme
expect $short "xcodegen writing the project from project.yml leaves the label clean (the project is made at build time, not a source)"
fresh
mkdir -p $t/repo/docs/legal
print -r -- terms > $t/repo/docs/legal/TERMS.md
expect "$short+dirty" "a legal page that git does not have marks the label dirty"
fresh
print -r -- 'let x = 3' > $t/repo/Backroom/App.swift
g add Backroom/App.swift
expect "$short+dirty" "a change that is staged but not committed marks the label dirty"
fresh
rm $t/repo/Backroom/App.swift
expect "$short+dirty" "a tracked file deleted from the copy marks the label dirty"
fresh
print -r -- finder > $t/repo/Backroom/.DS_Store
expect $short "a file git ignores under Backroom leaves the label clean"
fresh
g mv $t/repo/Backroom/App.swift $t/repo/Backroom/Main.swift
expect "$short+dirty" "a tracked file renamed with git mv marks the label dirty"
exit $fail
