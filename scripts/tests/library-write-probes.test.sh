#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/root/scripts $t/root/Backroom/Debug $t/bin $t/home
cp $here/library-write-probes.sh $t/root/scripts/
print -r -- '#!/bin/sh
exit 0' > $t/root/scripts/ensure-metal-toolchain.sh
cp $t/root/scripts/ensure-metal-toolchain.sh $t/root/scripts/refresh-stub-cache.sh
cp $t/root/scripts/ensure-metal-toolchain.sh $t/bin/xcodegen
print -r -- '#!/bin/zsh
print -r -- "$*" > $FAKE_ARGS
keep=0
[[ " $* " == *" -IDEBuildingContinueBuildingAfterErrors=YES "* ]] && keep=1
for f in Backroom/Debug/*Probes.swift; do
  hit=0
  while IFS=$'"'"'\t'"'"' read -r name want || [[ -n $name ]]; do
    [[ -n $name ]] || continue
    line=$(grep -nw -- "$name" $f | head -1 | cut -d: -f1)
    [[ -n $line ]] && { print -r -- "/x/$f:$line:5: error: $want"; hit=1 }
  done < $FAKE_REFUSED
  (( hit && ! keep )) && break
done
exit 65' > $t/bin/xcodebuild
chmod +x $t/root/scripts/*.sh $t/bin/*
print -r -- '#if LIBRARY_WRITE_PROBES
func firstProbe() {}
func secondProbe() {}
#endif' > $t/root/Backroom/Debug/LibraryWriteProbes.swift
table=$t/root/scripts/library-write-probes.tsv
rows=$'firstProbe\tmissing argument\nsecondProbe\tcannot find token\n'
run() { PATH=$t/bin:$PATH HOME=$t/home AMR_PROBES_LOCKED=1 AMR_GUARD_ROOT=$t/root FAKE_REFUSED=$t/refused FAKE_ARGS=$t/args zsh $t/root/scripts/library-write-probes.sh > $t/out 2>&1 }
print -rn -- $rows > $t/refused
print -rn -- $rows > $table
run || { echo "FAIL: a run where every probe is refused as its row says did not pass:"; cat $t/out; exit 1 }
[[ $(grep -c '^ok: ' $t/out) == 2 ]] || { echo "FAIL: a well-formed run did not print one ok line per row:"; cat $t/out; exit 1 }
rm $table
run && { echo "FAIL: a missing probe table passed"; exit 1 }
: > $table
run && { echo "FAIL: an empty probe table passed"; cat $t/out; exit 1 }
print -r -- '' > $table
run && { echo "FAIL: a probe table of one blank line passed"; cat $t/out; exit 1 }
print -rn -- ${rows%$'\n'} > $table
run && { echo "FAIL: a table whose last row has no line end passed with fewer ok lines than rows"; cat $t/out; exit 1 }
print -rn -- $'firstProbe\tmissing argument\n\nsecondProbe\tcannot find token\n' > $table
run || { echo "FAIL: a blank line between rows was counted as a row:"; cat $t/out; exit 1 }
print -r -- '#if NOTICE_PROBES
func thirdProbe() {}
#endif' > $t/root/Backroom/Debug/NoticeProbes.swift
ntable=$t/root/scripts/notice-probes.tsv
third=$'thirdProbe\tcannot convert\n'
print -rn -- $rows > $table
print -rn -- $third > $ntable
print -rn -- $rows$third > $t/refused
run || { echo "FAIL: a run where the probes of both probe files are refused did not pass:"; cat $t/out; exit 1 }
[[ $(grep -c '^ok: ' $t/out) == 3 ]] || { echo "FAIL: a run with two probe files did not print one ok line per row of both tables:"; cat $t/out; exit 1 }
grep -q 'LIBRARY_WRITE_PROBES' $t/args && grep -q 'NOTICE_PROBES' $t/args || { echo "FAIL: the build did not turn on each probe file's condition:"; cat $t/args; exit 1 }
print -rn -- $rows > $t/refused
run && { echo "FAIL: a probe of the second probe file that compiled passed"; cat $t/out; exit 1 }
grep -q 'thirdProbe' $t/out || { echo "FAIL: a probe of the second probe file that compiled was not named:"; cat $t/out; exit 1 }
print -rn -- $rows$third > $t/refused
rm $ntable
run && { echo "FAIL: a second probe file with no table passed"; cat $t/out; exit 1 }
echo "library-write-probes: ok"
