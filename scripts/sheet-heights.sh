#!/bin/sh
root="${1:-$(dirname "$0")/../Backroom}"
hits=$(grep -rnE '\.presentation(DragIndicator|Detents)\(' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -v '/SheetHeights\.swift:')
[ -z "$hits" ] || { echo "Set sheet heights only with .sheetHeights(...) (SheetHeights.swift): it shows the drag bar only when the sheet can go from half to full screen."; echo "$hits"; exit 1; }
uikit=$(grep -rnE 'prefersGrabberVisible|\.detents *=' "$root" --include='*.swift' | grep -v '/MCUI/' | grep -v '/SheetHeights\.swift:')
[ -z "$uikit" ] || { echo "UIKit sheets go through FittedSheet or HostedSheet (SheetHeights.swift), so their drag bar follows the same rule: shown only when the sheet can go from half to full screen."; echo "$uikit"; exit 1; }
if [ -n "$1" ]; then python3 "$(dirname "$0")/sheet-heights.py" "$1"; else python3 "$(dirname "$0")/sheet-heights.py"; fi
