#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
rev=${1:-HEAD}
old=AppleMusic; old+=Replica
project=Backroom.xcodeproj/project.pbxproj
git cat-file -e "${rev}:$project" 2>/dev/null || project=$old.xcodeproj/project.pbxproj
listed=$(git show "${rev}:$project" | sed -n 's/.*isa = PBXFileReference;.* path = \([^;]*\.swift\);.*/\1/p' | tr -d '"' | sort -u)
[[ -n "$listed" ]] || { print "could not read the project file at $rev"; exit 1 }
tracked=$(git ls-tree -r --name-only "$rev" | grep '\.swift$' | sed 's#.*/##' | sort -u)
missing=$(comm -23 <(print -r -- "$listed") <(print -r -- "$tracked"))
if [[ -n "$missing" ]]; then
  print "The project file lists Swift files that are not in git (a clean copy won't build):"; print -r -- "$missing"; exit 1
fi
