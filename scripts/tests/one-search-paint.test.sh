#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
t=$(mktemp -d "$tmpdir/amr-paint.XXXXXX") || exit 1
print -r -- $'a = Self.buildRows(x)\nb = Self.buildRows(y)' > "$t/two.swift"
scripts/one-search-paint.sh "$t/two.swift" >/dev/null && { print "one-search-paint missed two paint calls"; exit 1 }
print -r -- 'a = Self.buildRows(x)' > "$t/one.swift"
scripts/one-search-paint.sh "$t/one.swift" >/dev/null || { print "one-search-paint refused one paint call"; exit 1 }
scripts/one-search-paint.sh "$t/nope" >/dev/null 2>&1 && { print "one-search-paint passed a missing path"; exit 1 }
scripts/one-search-paint.sh || exit 1
