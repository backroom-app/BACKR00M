#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lead-credit-test
src=$tmpdir/lead-credit.swift
{
  print -r -- "import Foundation"
  print -r -- "enum Credits {"
  sed -n '/nonisolated static func creditNames/,/^    }$/p;/nonisolated static func leadCredit/,/^    }$/p' Backroom/Backend/Library/MediaLibrary.swift
  print -r -- "}"
} > "$src"
swiftc -o "$out" "$src" scripts/tests/lead-credit/main.swift 2>&1 || exit 1
"$out"
