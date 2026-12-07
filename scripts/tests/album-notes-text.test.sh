#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/album-notes-text-test
notes=$tmpdir/album-notes.swift
{
  print -r -- 'import Foundation'
  print -r -- 'enum Notes {'
  awk '
    /static let (italicMark|notesMarker) / { print; next }
    /static func (notesMarkdown|pageNotes)\(/ { copying = 1 }
    copying { print }
    copying && /^    }$/ { copying = 0 }
  ' AppleMusicReplica/Backend/Search/AppleSearchSuggestions.swift
  print -r -- '}'
} > $notes
swiftc -o "$out" AppleMusicReplica/Backend/Search/HTMLText.swift $notes scripts/tests/album-notes-text/main.swift 2>&1 || exit 1
"$out"
