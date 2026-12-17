#!/bin/zsh
cd "${0:A:h}/../.."
python3 -I - Backroom/Views/Onboarding/Tips.swift <<'PY'
import re, sys
text = open(sys.argv[1]).read()
start = text.find("private struct AnchoredTip: ViewModifier")
if start < 0:
    print("FAIL AnchoredTip is gone from Tips.swift"); sys.exit(1)
body = text[start:text.find("\n}\n", start)]
fail = 0
if re.search(r"action: \{ fits = \$0 \}\s*\.parkedTip\(", body):
    print("FAIL the tip's popover anchor sits on the view itself, so its UIKit source view can take the view's taps (phone log: lyric taps hit PopoverSourceView)"); fail = 1
if not re.search(r"\.overlay \{\s*Color\.clear\s*\.parkedTip\(tip, showing: fits && works && active, arrowEdge: arrowEdge\)\s*\.allowsHitTesting\(false\)\s*\}", body):
    print("FAIL every tip hangs on a clear overlay that takes no touch, so a tip anchor never stops a tap, whether a tip shows or not"); fail = 1
sys.exit(fail)
PY
