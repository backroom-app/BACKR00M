#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
d=$(mktemp -d "$tmpdir/amr-leave.XXXXXX") || exit 1
trap 'rm -rf "$d"' EXIT
a=AppleMusic; a+=Replica/
bad=(
  "f=${a}Views/ZZProbe.swift"
  "print x > ${a}Views/ZZProbe.swift"
  "echo x >> \"\$PWD/${a}Views/ZZProbe.swift\""
  "touch ${a}Views/ZZProbe.swift"
  "cp /tmp/probe.swift ${a}Views/ZZProbe.swift"
  "rm -f ${a}Views/ZZProbe.swift"
)
for line in $bad; do
  print -r -- "$line" > $d/bad.test.sh
  scripts/tests-leave-app-tree-alone.sh $d >/dev/null && { print -r -- "tests-leave-app-tree-alone missed: $line"; exit 1 }
done
rm -f $d/bad.test.sh
good=(
  "swiftc -o \"\$out\" ${a}Views/Foo.swift main.swift"
  "cp ${a}Views/Foo.swift \"\$out/Foo.swift\""
  "print x > \"\$probe_root/${a}Views/ZZProbe.swift\""
)
for line in $good; do
  print -r -- "$line" > $d/good.test.sh
  scripts/tests-leave-app-tree-alone.sh $d || { print -r -- "tests-leave-app-tree-alone flagged a clean line: $line"; exit 1 }
done
scripts/tests-leave-app-tree-alone.sh || exit 1
