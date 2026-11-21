#!/bin/zsh
cd "${0:A:h}/.."
hits=$(find AppleMusicReplica -name '*.swift' -exec awk '
  FNR == 1 { open = 0; depth = 0 }
  /confirmationDialog\(|\.alert\(/ && !open { open = 1; depth = 0 }
  open {
    if (tolower($0) ~ /quality|lossless|hi-res|file type|flac|alac|kbps/) print FILENAME ":" FNR ": " $0
    n = gsub(/\{/, "&"); m = gsub(/\}/, "&")
    depth += n - m
    if (depth <= 0 && n + m > 0) open = 0
  }
' {} +)
if [[ -n "$hits" ]]; then
  print -r -- "Confirmation dialogs and alerts must not mention audio quality or file type:"; print -r -- "$hits"; exit 1
fi
