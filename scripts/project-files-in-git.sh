#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
rev=${1:-HEAD}
fail=0
tracked=$(git ls-tree -r --name-only "$rev" -- Backroom.xcodeproj)
if [[ -n $tracked ]]; then
  print -r -- "Backroom.xcodeproj is in git at $rev. xcodegen makes it from project.yml at every build, so a tracked copy goes stale and marks every build's label dirty:"
  print -r -- "$tracked"; fail=1
fi
git show "$rev:.gitignore" 2>/dev/null | grep -qx 'Backroom.xcodeproj/' || { print -r -- ".gitignore at $rev does not ignore Backroom.xcodeproj/"; fail=1 }
spec=$(git show "$rev:project.yml" 2>/dev/null) || { print -r -- "could not read project.yml at $rev"; exit 1 }
for p in ${(f)"$(print -r -- "$spec" | sed -n 's/^ *-\{0,1\} *path: *//p')"}; do
  git cat-file -e "$rev:$p" 2>/dev/null || { print -r -- "project.yml at $rev names $p, which git does not have (a clean copy would not build)"; fail=1 }
done
exit $fail
