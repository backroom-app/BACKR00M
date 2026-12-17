#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
generated=(docs/map docs/DESIGN-MAP.md)
for p in $generated; do
  [[ -z $(git ls-files -- $p) ]] || { print -r -- "FAIL: $p is in git; it is written by scripts/maps.sh and must stay out of git (git rm -r --cached $p)"; fail=1 }
  git check-ignore -q --no-index -- $p/INDEX.md 2>/dev/null || git check-ignore -q --no-index -- $p 2>/dev/null || { print -r -- "FAIL: $p is not in .gitignore"; fail=1 }
done
lists=(scripts/mutations.tsv scripts/gate/portable.txt scripts/gate/mac.txt TODO.md docs/maintainability-map/mac-owed.md)
for f in $lists; do
  [[ $(git check-attr merge -- $f | awk '{print $NF}') == union ]] || { print -r -- "FAIL: $f has no merge=union in .gitattributes"; fail=1 }
done
g() { git -C $tmpdir/r -c user.name=t -c user.email=t@t -c commit.gpgsign=false "$@" }
mkdir -p $tmpdir/r && g init -q -b main
cp .gitattributes $tmpdir/r/ 2>/dev/null
for f in $lists; do mkdir -p $tmpdir/r/${f:h}; printf 'one\ntwo\n' > $tmpdir/r/$f; done
g add -A && g commit -qm base
g checkout -qb left
for f in $lists; do print -r -- left-line >> $tmpdir/r/$f; done
g commit -qam left
g checkout -q main
for f in $lists; do print -r -- right-line >> $tmpdir/r/$f; done
g commit -qam right
if g merge -q --no-edit left >/dev/null 2>&1; then
  for f in $lists; do
    grep -qx left-line $tmpdir/r/$f && grep -qx right-line $tmpdir/r/$f || { print -r -- "FAIL: the merge of $f lost a line"; fail=1 }
    grep -q '^<<<<<<<' $tmpdir/r/$f && { print -r -- "FAIL: $f has conflict marks"; fail=1 }
  done
else
  print -r -- "FAIL: two branches each adding a line to the list files conflicted: $(g diff --name-only --diff-filter=U | tr '\n' ' ')"; fail=1
fi
[[ -x scripts/maps.sh ]] || { print -r -- "FAIL: scripts/maps.sh is missing"; fail=1 }
if [[ -x scripts/maps.sh ]]; then
  cp -R scripts/tests/design-map/Backroom $tmpdir/ && mkdir -p $tmpdir/docs
  CODE_MAP_ROOT=$tmpdir DESIGN_MAP_ROOT=$tmpdir scripts/maps.sh >/dev/null 2>&1 || { print -r -- "FAIL: scripts/maps.sh failed"; fail=1 }
  [[ -s $tmpdir/docs/map/INDEX.md && -s $tmpdir/docs/DESIGN-MAP.md ]] || { print -r -- "FAIL: scripts/maps.sh did not write docs/map/INDEX.md and docs/DESIGN-MAP.md"; fail=1 }
fi
(( fail )) || print -r -- "ok: maps are generated and ignored; list files merge by union"
exit $fail
