#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/lead-credit-test
src=${TMPDIR:-/tmp}/lead-credit.swift
{
  print -r -- "import Foundation"
  print -r -- "enum Credits {"
  sed -n '/nonisolated static func creditNames/,/^    }$/p;/nonisolated static func leadCredit/,/^    }$/p' AppleMusicReplica/Backend/Local/MediaLibrary.swift
  print -r -- "}"
} > "$src"
swiftc -o "$out" "$src" scripts/tests/lead-credit/main.swift 2>&1 || exit 1
"$out"
