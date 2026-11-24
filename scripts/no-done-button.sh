#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE '(Button|Text|Label)\((.*[?:] *)?"Done"' "$root" --include='*.swift' | grep -v '/MCUI/')
[ -z "$hits" ] || { echo "No Done buttons: name the action (Save), or let the sheet close by swiping down:"; echo "$hits"; exit 1; }
