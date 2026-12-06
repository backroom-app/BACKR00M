#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
print -r -- 'let here: CGFloat = page == 0 ? 0 : 1' > $tmpdir/bad.swift
scripts/home-page-by-name.sh $tmpdir/bad.swift >/dev/null && { print "FAIL a page number check is let through"; exit 1 }
print -r -- 'SwipePager(count: 2, page: $libraryPage' > $tmpdir/bad2.swift
scripts/home-page-by-name.sh $tmpdir/bad2.swift >/dev/null && { print "FAIL a fixed page count is let through"; exit 1 }
print -r -- 'if HomePage.shown[libraryPage] == .library {' > $tmpdir/good.swift
scripts/home-page-by-name.sh $tmpdir/good.swift >/dev/null || { print "FAIL a check by name is blocked"; exit 1 }
scripts/home-page-by-name.sh $tmpdir/nope.swift >/dev/null && { print "FAIL a missing file passes"; exit 1 }
scripts/home-page-by-name.sh || exit 1
print "ok home pages are picked by name"
