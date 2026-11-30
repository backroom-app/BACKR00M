#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-sidecar-test
swiftc -o "$out" AppleMusicReplica/Backend/Lyrics/LyricSidecar.swift scripts/tests/lyric-sidecar/main.swift 2>&1 || exit 1
fail=0
"$out" "$tmpdir" || fail=1
if grep -rnE 'appendingPathExtension\("(lrc|ttml)"\)' AppleMusicReplica --include='*.swift'; then
  echo "FAIL looked-up lyrics are never written beside the song; lyric files there are read only, through LyricSidecar"; fail=1
fi
exit $fail
