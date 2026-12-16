#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
service=$app/Backend/Lyrics/LyricsService.swift
rules=$tmpdir/lyric-file-read-rules.swift
{
  print -r -- 'import Foundation'
  print -r -- 'enum LyricsService {'
  for name in exportLRC parseLRC; do
    awk -v name="$name" '
      $0 ~ "^    static nonisolated func " name "\\(" { copying = 1 }
      copying { print }
      copying && /^    }$/ { copying = 0 }
    ' $service
  done
  print -r -- '}'
} > $rules
sed 's/^import Foundation$/import Foundation\
#if canImport(FoundationXML)\
import FoundationXML\
#endif/' $app/Backend/Lyrics/TTMLParser.swift > $tmpdir/TTMLParser.swift
out=$tmpdir/lyric-file-read-test
if ! swiftc -swift-version 6 -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Lyrics/LyricSidecar.swift $app/Core/Lyrics/LRCParser.swift \
     $app/Backend/Lyrics/LyricFileRead.swift $tmpdir/TTMLParser.swift $rules \
     scripts/tests/lyric-file-read/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the lyric file read test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
puts=$(grep -c 'embeddedLines\.put(' $service)
guarded=$(grep -c 'canKeep(cancelled: Task\.isCancelled) { embeddedLines\.put(' $service)
if [[ $puts -eq 0 || $puts -ne $guarded ]]; then
  print -r -- "FAIL lyric search keeps a tag answer without checking that the read finished and the build was not cancelled"; exit 1
fi
mkdir -p $tmpdir/songs
"$out" $tmpdir/songs
