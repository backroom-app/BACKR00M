#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
limit=1000
port=Views/MC${:-UI}
over() {
  local root=$1
  (cd $root && find Backroom Tests -name '*.swift' -not -path "*/$port/*" 2>/dev/null | sort | while IFS= read -r f; do
    n=$(wc -l < $f | tr -d ' ')
    (( n > limit )) && print -r -- "$f ($n lines)"
  done)
}
big=$(over .)
[[ -n $big ]] && { print -r -- "FAIL Swift files over $limit lines (split them by feature, see TODO.md 'split big files'; only Backroom/$port, the Apple Now Playing port, is exempt):"; print -r -- "$big"; fail=1 }
mkdir -p $tmpdir/Backroom/$port $tmpdir/Backroom/Views/Album $tmpdir/Tests
for i in {1..1001}; do print "let a$i = $i"; done > $tmpdir/Backroom/$port/Port.swift
for i in {1..1000}; do print "let b$i = $i"; done > $tmpdir/Backroom/Views/Album/Fits.swift
[[ -z $(over $tmpdir) ]] || { print -r -- "FAIL the size rule flags the Now Playing port or a file of exactly $limit lines"; fail=1 }
print "let c = 0" >> $tmpdir/Backroom/Views/Album/Fits.swift
[[ -n $(over $tmpdir) ]] || { print -r -- "FAIL the size rule misses a $(( limit + 1 ))-line app file"; fail=1 }
cp $tmpdir/Backroom/$port/Port.swift $tmpdir/Tests/Big.swift
rm $tmpdir/Backroom/Views/Album/Fits.swift
[[ -n $(over $tmpdir) ]] || { print -r -- "FAIL the size rule misses a big test file"; fail=1 }
exit $fail
