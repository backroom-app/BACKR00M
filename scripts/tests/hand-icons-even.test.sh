#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d)
trap 'rm -rf $tmpdir' EXIT
fail=0
bad=list.bullet,list.bullet.rectangle,trash,circle,plus
good=ellipsis,magnifyingglass,music.note.list,chart.bar.xaxis,person.2
python3 scripts/tests/hand-icons-even/measure.py scripts/handdrawn/outlines.json Backroom/Assets.xcassets $bad,$good || fail=1
if python3 scripts/handdrawn/make-symbolsets.py scripts/handdrawn/outlines.json $tmpdir >/dev/null 2>&1; then
  for style in HandDrawnB HandDrawnBig; do
    diff -rq $tmpdir/$style Backroom/Assets.xcassets/$style >/dev/null || { print -r -- "Backroom/Assets.xcassets/$style is not what scripts/handdrawn/make-symbolsets.py draws from scripts/handdrawn/outlines.json: every icon comes from the one rule, so regenerate them all"; fail=1 }
  done
else
  print -r -- "scripts/handdrawn/make-symbolsets.py could not draw the icons from scripts/handdrawn/outlines.json"; fail=1
fi
exit $fail
