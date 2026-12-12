tdd_folder() {
  [[ $1 == scripts/tests/*.test.sh ]] && print -r -- ${1%.test.sh}
}
tdd_driver() {
  local p=$1 name
  [[ $p == scripts/tests/*/* ]] || { print -r -- $p; return }
  name=${${p#scripts/tests/}%%/*}
  [[ $name == lib ]] && return
  print -r -- scripts/tests/$name.test.sh
}
tdd_show() {
  if [[ -n $1 ]]; then git show "$1:$2"; else cat -- $2; fi
}
tdd_hash() {
  local test=$1 rev=$2 dir files f
  dir=$(tdd_folder $test)
  if [[ -n $dir && -n $rev ]]; then
    files=(${(f)"$(git ls-tree -r --name-only $rev -- $dir/ 2>/dev/null | LC_ALL=C sort)"})
  elif [[ -n $dir && -d $dir ]]; then
    files=(${(f)"$(find $dir -type f 2>/dev/null | LC_ALL=C sort)"})
  fi
  if (( ! ${#files} )); then
    tdd_show "$rev" $test | shasum -a 256 | cut -d' ' -f1
    return
  fi
  for f in $test $files; do
    print -r -- "$f $(tdd_show "$rev" $f | shasum -a 256 | cut -d' ' -f1)"
  done | shasum -a 256 | cut -d' ' -f1
}
