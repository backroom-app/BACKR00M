#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(find "$root" -name '*.swift' -exec awk '
  FNR == 1 { armed = 0 }
  /simultaneousGesture\(/ { armed = 4 }
  armed > 0 && /DragGesture\(minimumDistance: *0/ { print FILENAME ":" FNR; armed = 0; next }
  armed > 0 { armed-- }
' {} +)
if [[ -n "$hits" ]]; then
  print -r -- "A drag that starts on touch-down and runs alongside other gestures holds the finger, so Now Playing can't be swiped closed. Read the touch point from LastTouch instead."
  print -r -- "$hits"; exit 1
fi
