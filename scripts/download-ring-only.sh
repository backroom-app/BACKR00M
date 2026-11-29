#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE 'Slider\(value: *\.constant|ProgressView\(value: *[A-Za-z.]*(progress|fraction)' "$root" --include='*.swift' | grep -v '/MCUI/')
[ -z "$hits" ] || { echo "Download progress is the shared DownloadRing, never a bar or slider:"; echo "$hits"; exit 1; }
