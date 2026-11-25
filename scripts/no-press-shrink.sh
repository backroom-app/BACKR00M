#!/bin/zsh
cd "${0:A:h}/.."
root="${1:-AppleMusicReplica}"
hits=$(grep -rnE 'scaleEffect\((configuration\.isPressed|pressed|isPressed)' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -v '/NowPlayingView.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Glass buttons keep the system liquid glass press (swell); never shrink a button on press:"; print -r -- "$hits"; exit 1
fi
