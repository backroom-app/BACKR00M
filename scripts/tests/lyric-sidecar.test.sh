#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
if grep -rnE 'appendingPathExtension\("(lrc|ttml)"\)' Backroom --include='*.swift'; then
  echo "FAIL looked-up lyrics are never written beside the song; lyric files there are read only, through LyricSidecar"; fail=1
fi
exit $fail
