#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
cp -R Stubs $tmpdir/Stubs
rm -f $tmpdir/Stubs/**/*.swiftinterface(N)
if [[ -n $AMR_STUBS_GEN ]]; then
  zsh $AMR_STUBS_GEN $tmpdir/Stubs || { print -r -- "stubs-fresh: the stand-in generator failed"; exit 1 }
else
  bash $tmpdir/Stubs/gen.sh >$tmpdir/gen.log 2>&1 || { cat $tmpdir/gen.log; print -r -- "stubs-fresh: Stubs/gen.sh failed with this Xcode"; exit 1 }
fi
patch=$tmpdir/stubs.patch
for fresh in $tmpdir/Stubs/**/*.swiftinterface(N); do
  rel=Stubs/${fresh#$tmpdir/Stubs/}
  if [[ -f $rel ]]; then
    diff -u --label a/$rel --label b/$rel $rel $fresh >> $patch
  else
    diff -u --label /dev/null --label b/$rel /dev/null $fresh >> $patch
  fi
done
for kept in Stubs/**/*.swiftinterface(N); do
  [[ -f $tmpdir/$kept ]] || diff -u --label a/$kept --label /dev/null $kept /dev/null >> $patch
done
if [[ -s $patch ]]; then
  print -r -- "stubs-fresh: the committed stubs are not what Stubs/gen.sh makes with $(xcrun swiftc --version 2>/dev/null | head -1). Regenerate them in a commit of their own (apply the patch between the lines with git apply):"
  print -r -- "----- stubs patch -----"
  cat $patch
  print -r -- "----- end stubs patch -----"
  exit 1
fi
print -r -- "stubs-fresh: ok"
