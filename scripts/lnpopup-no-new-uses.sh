#!/bin/sh
# The music bar on screen is Apple's tab accessory. LNPopup is legacy: no new
# file may import it (the list below is the files that already did).
cd "$(dirname "$0")/.." || exit 1
[ -f scripts/lnpopup-allowed.txt ] || { echo "scripts/lnpopup-allowed.txt is missing: it lists the files allowed to import LNPopup (empty when none are)"; exit 1; }
new=$(grep -rln "import LNPopup" AppleMusicReplica --include='*.swift' | sort | comm -23 - scripts/lnpopup-allowed.txt)
[ -z "$new" ] || { echo "New LNPopup use (use Apple's bar instead):"; echo "$new"; exit 1; }
