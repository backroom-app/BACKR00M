#!/bin/zsh
cd "${0:A:h}/../.."
scripts/project-files-in-git.sh aab02958 >/dev/null && { print "project-files-in-git missed files listed but not in git (aab02958)"; exit 1 }
scripts/project-files-in-git.sh || exit 1
