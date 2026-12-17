#!/bin/sh
root="${1:-$(dirname "$0")/../Backroom}"
hits=$(grep -rnE '\.presentation(DragIndicator|Detents)\(' "$root" --include='*.swift' | grep -vE '/(MCUI|MusicNP)/' | grep -v '/SheetHeights\.swift:')
[ -z "$hits" ] || { echo "Set sheet heights only with .fittedSheetHeights() (SheetHeights.swift): a sheet opens at its content's height and shows the drag bar only when the content does not fit and it can grow to full screen."; echo "$hits"; exit 1; }
uikit=$(grep -rnE 'prefersGrabberVisible|\.detents *=' "$root" --include='*.swift' | grep -vE '/(MCUI|MusicNP)/' | grep -v '/SheetHeights\.swift:')
[ -z "$uikit" ] || { echo "UIKit sheets go through FittedSheet or HostedSheet (SheetHeights.swift), so their drag bar follows the same rule: shown only when the content does not fit and the sheet can grow to full screen."; echo "$uikit"; exit 1; }
if [ -n "$1" ]; then python3 "$(dirname "$0")/sheet-heights.py" "$1"; else python3 "$(dirname "$0")/sheet-heights.py"; fi
