#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
dir=scripts/tests/release-nslog
[[ -x scripts/release-nslog.sh ]] || { print -r -- "scripts/release-nslog.sh is missing"; exit 1 }
fail=0
: > $tmpdir/empty.baseline
mkdir -p $tmpdir/good $tmpdir/bad $tmpdir/good/Views/MCUI $tmpdir/good/Views/Settings/Chroma $tmpdir/good/Debug
cp -R $dir/good/. $tmpdir/good/
cp -R $dir/bad/. $tmpdir/bad/
cp $dir/bad/Backend/ReleaseLog.swift $tmpdir/good/Views/MCUI/
cp $dir/bad/Backend/ReleaseLog.swift $tmpdir/good/Views/Settings/Chroma/
cp $dir/bad/Backend/ReleaseLog.swift $tmpdir/good/Debug/
out=$(RELEASE_NSLOG_BASELINE=$tmpdir/empty.baseline scripts/release-nslog.sh $tmpdir/good 2>&1) || {
  print -r -- "NSLog inside #if DEBUG, or in an exempt folder, was flagged:"; print -r -- "$out"; fail=1
}
out=$(RELEASE_NSLOG_BASELINE=$tmpdir/empty.baseline scripts/release-nslog.sh $tmpdir/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "NSLog in a Release build passed the guard"; fail=1 }
for f in ReleaseLog.swift ElseBranch.swift; do
  print -r -- "$out" | grep -q "$f" || { print -r -- "guard missed $f"; fail=1 }
done
RELEASE_NSLOG_BASELINE=$tmpdir/listed.baseline scripts/release-nslog.sh --write-baseline $tmpdir/bad
out=$(RELEASE_NSLOG_BASELINE=$tmpdir/listed.baseline scripts/release-nslog.sh $tmpdir/bad 2>&1) || {
  print -r -- "a listed NSLog was flagged:"; print -r -- "$out"; fail=1
}
out=$(scripts/release-nslog.sh 2>&1) || { print -r -- "the app has a new NSLog in Release code:"; print -r -- "$out"; fail=1 }
exit $fail
