#!/bin/zsh
here=${0:A:h}
cd "${MUTATIONS_ROOT:-$here/..}" || exit 1
list=${MUTATIONS_LIST:-scripts/mutations.tsv}
shard=${MUTATIONS_SHARD-0/1}
if [[ $shard =~ '^([0-9]+)/([0-9]+)$' ]] && (( match[2] > 0 && match[1] < match[2] )); then
  part=$(( match[1] )) parts=$(( match[2] ))
else
  print -r -- "mutations: MUTATIONS_SHARD must be i/n with 0 <= i < n (for example 0/3), not '$shard'"; exit 2
fi
command -v swift >/dev/null 2>&1 || { print -r -- "mutations: needs swift"; exit 2 }
copy=$(mktemp -d) || exit 2
trap 'rm -rf "$copy"' EXIT
mkdir -p $copy/Backroom/Resources
cp Package.swift $copy/ && cp -R Backroom/Core $copy/Backroom/ && cp -R Tests $copy/ || exit 2
[[ -f Backroom/Resources/PlaceNames.tsv ]] && cp Backroom/Resources/PlaceNames.tsv $copy/Backroom/Resources/
build=$copy/.build
(cd $copy && swift build --build-tests --scratch-path $build >/dev/null 2>&1) || { print -r -- "mutations: the unchanged copy does not build"; exit 2 }
stamp=$(( $(date +%s) + 10 ))
write() {
  stamp=$((stamp + 2))
  python3 -c 'import os, sys; p, src, t = sys.argv[1:4]; open(p, "w").write(open(src).read()); os.utime(p, (int(t), int(t)))' $1 $2 $stamp
}
killed=0 survived=0 unbuilt=0 stale=0 index=-1 picked=0
while IFS=$'\t' read -r file original replacement suite why; do
  [[ $file == file || -z $file ]] && continue
  index=$((index + 1))
  (( index % parts == part )) || continue
  picked=$((picked + 1))
  target=$copy/$file
  n=$(python3 -c 'import sys; print(open(sys.argv[1]).read().count(sys.argv[2]))' $target "$original" 2>/dev/null)
  if [[ $n != 1 ]]; then
    print -r -- "STALE ($why): '$original' occurs ${n:-0} times in $file"
    stale=$((stale + 1)); continue
  fi
  cp $target $copy/original.swift
  python3 -c 'import sys; src, a, b, out = sys.argv[1:5]; open(out, "w").write(open(src).read().replace(a, b))' $target "$original" "$replacement" $copy/planted.swift
  write $target $copy/planted.swift
  out=$(cd $copy && swift test --scratch-path $build --filter "BackroomCoreTests\\.$suite/" 2>&1); code=$?
  write $target $copy/original.swift
  ran=$(print -r -- "$out" | sed -n 's/.*Test run with \([0-9][0-9]*\) tests\{0,1\} .*/\1/p' | tail -1)
  if [[ $code -ne 0 && $out == *"recorded an issue"* ]]; then
    killed=$((killed + 1)); print -r -- "killed   $suite: $why"
  elif [[ $code -ne 0 ]]; then
    unbuilt=$((unbuilt + 1)); print -r -- "UNBUILT  $suite: $why: the plant does not build or the run crashed, so it proves nothing about the tests: $file '$original' -> '$replacement'"
  else
    survived=$((survived + 1)); print -r -- "SURVIVED $suite (${ran:-0} tests ran): $why: $file '$original' -> '$replacement'"
  fi
done < $list
print -r -- "mutations: shard $part/$parts planted $picked of $((index + 1)) rows"
print -r -- "mutations: $killed killed, $survived survived, $unbuilt did not build, $stale stale"
(( survived == 0 && unbuilt == 0 && stale == 0 ))
