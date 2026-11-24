#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE '\.presentation(DragIndicator|Detents)\(' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -v '/SheetHeights\.swift:')
[ -z "$hits" ] || { echo "Set sheet heights only with .sheetHeights(...) (SheetHeights.swift): it shows the drag bar only when the sheet can go from half to full screen."; echo "$hits"; exit 1; }
