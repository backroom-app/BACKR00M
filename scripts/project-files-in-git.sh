#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
rev=${1:-HEAD}
fail=0
tracked=$(git ls-tree -r --name-only "$rev" -- Backroom.xcodeproj)
if [[ -n $tracked ]]; then
  print -r -- "Backroom.xcodeproj is in git at $rev. xcodegen makes it from project.yml at every build, so a tracked copy goes stale and marks every build's label dirty:"
  print -r -- "$tracked"; fail=1
fi
ig=$(mktemp -d); trap 'rm -rf $ig' EXIT
git -C $ig init -q
for f in ${(f)"$(git ls-tree -r --name-only "$rev" | grep -E '(^|/)\.gitignore$')"}; do
  mkdir -p $ig/${f:h} && git show "$rev:$f" > $ig/$f
done
for f in Backroom.xcodeproj/project.pbxproj Backroom.xcodeproj/xcshareddata/xcschemes/Backroom.xcscheme; do
  git -C $ig check-ignore -q --no-index -- $f || { print -r -- "the .gitignore files at $rev do not ignore $f"; fail=1 }
done
spec=$(git show "$rev:project.yml" 2>/dev/null) || { print -r -- "could not read project.yml at $rev"; exit 1 }
for p in ${(f)"$(print -r -- "$spec" | sed -n 's/^ *-\{0,1\} *path: *//p')"}; do
  git cat-file -e "$rev:$p" 2>/dev/null || { print -r -- "project.yml at $rev names $p, which git does not have (a clean copy would not build)"; fail=1 }
done
exit $fail
