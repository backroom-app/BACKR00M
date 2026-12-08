#!/bin/zsh
[[ -n $AMR_PHONE_LOCKED ]] || AMR_PHONE_LOCKED=1 exec /usr/bin/lockf -k -t 3600 /tmp/amr-phone.lockfile $0 "$@"
export AMR_PHONE_LOCKED
root=${0:A:h:h}
commit=$(git -C $root rev-parse --short ${1:-create-backend}) || exit 1
clean=$root/.claude/worktrees/install-clean
last_file=$HOME/.amr-last-install
[[ -d $clean ]] || git -C $root worktree add -q --detach $clean $commit || exit 1
git -C $clean checkout -q -- . && git -C $clean checkout -q --detach $commit && git -C $clean clean -fdq -- AppleMusicReplica docs/legal Packages Stubs || exit 1
last=$(cat $last_file 2>/dev/null)
print -r -- "Installing $commit ($(git -C $root log -1 --format=%cd --date=format:'%b %-d %-I:%M%p' $commit))"
if [[ -n $last ]] && git -C $root merge-base --is-ancestor $last $commit 2>/dev/null; then
  changes=$(git -C $root log --reverse --format='- %s' $last..$commit -- AppleMusicReplica project.yml Packages Stubs)
  print -r -- "New since the build on the phone ($last):"
  print -r -- "${changes:-- no app changes (notes, tests or tools only)}"
else
  print -r -- "Latest app changes:"
  git -C $root log -5 --format='- %s' $commit -- AppleMusicReplica project.yml Packages Stubs
fi
AMR_DD=$HOME/Library/Developer/Xcode/DerivedData/amr-build-clean $clean/scripts/sign-install.sh "${@:2}" || exit 1
print -r -- $commit > $last_file
