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
while IFS=$'"'"'\t'"'"' read -r name want || [[ -n $name ]]; do
  [[ -n $name ]] || continue
  line=$(grep -nw -- "$name" Backroom/Debug/LibraryWriteProbes.swift | head -1 | cut -d: -f1)
  print -r -- "/x/Backroom/Debug/LibraryWriteProbes.swift:$line:5: error: $want"
done < $FAKE_REFUSED
exit 65' > $t/bin/xcodebuild
chmod +x $t/root/scripts/*.sh $t/bin/*
print -r -- 'func firstProbe() {}
func secondProbe() {}' > $t/root/Backroom/Debug/LibraryWriteProbes.swift
table=$t/root/scripts/library-write-probes.tsv
rows=$'firstProbe\tmissing argument\nsecondProbe\tcannot find token\n'
run() { PATH=$t/bin:$PATH HOME=$t/home AMR_PROBES_LOCKED=1 AMR_GUARD_ROOT=$t/root FAKE_REFUSED=$t/refused zsh $t/root/scripts/library-write-probes.sh > $t/out 2>&1 }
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
echo "library-write-probes: ok"
