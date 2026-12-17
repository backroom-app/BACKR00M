#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
bad=list.bullet,list.bullet.rectangle,trash,circle,plus
good=ellipsis,magnifyingglass,music.note.list,chart.bar.xaxis,person.2
python3 scripts/tests/hand-icons-even/measure.py scripts/handdrawn/outlines.json Backroom/Assets.xcassets $bad,$good || fail=1
if python3 scripts/handdrawn/make-symbolsets.py scripts/handdrawn/outlines.json $tmpdir >/dev/null 2>&1; then
  for style in HandDrawnB; do
    diff -rq $tmpdir/$style Backroom/Assets.xcassets/$style >/dev/null || { print -r -- "Backroom/Assets.xcassets/$style is not what scripts/handdrawn/make-symbolsets.py draws from scripts/handdrawn/outlines.json: every icon comes from the one rule, so regenerate them all"; fail=1 }
  done
else
  print -r -- "scripts/handdrawn/make-symbolsets.py could not draw the icons from scripts/handdrawn/outlines.json"; fail=1
fi
cut=$(python3 -c '
import json, sys
icons = json.load(open(sys.argv[1]))
for name, icon in sorted(icons.items()):
    xs = [float(p.split(",")[0]) for c in icon["contours"] for p in c["points"].split()]
    if xs and (min(xs) < icon.get("left", 0) + 0.5 or max(xs) > icon["width"] - 0.5):
        print(name)
' scripts/handdrawn/outlines.json)
[[ -z $cut ]] || { print -r -- "FAIL these icons were traced from a picture narrower than their drawing, so a side is sliced flat; render them with room on both sides (scripts/handdrawn/render-symbols.swift) and trace them again (scripts/handdrawn/trace-outlines.py):"; print -r -- "$cut"; fail=1 }
exit $fail
