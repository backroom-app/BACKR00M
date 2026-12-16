#!/bin/zsh
cd "${0:A:h}/../.."
f=${1:-Backroom/Views/Stats/RadioView.swift}
bad=0
body() {
  awk -v name="$1" '
    index($0, "func " name "(") || index($0, "var " name ":") { on = 1; depth = 0 }
    on { print; n = gsub(/\{/, "{"); m = gsub(/\}/, "}"); depth += n - m; if (depth <= 0 && n + m > 0) exit }
  ' $f
}
for page in artistsPage albumsPage songsPage; do
  body $page | grep -q 'rankedHeader(' && { print "FAIL: $page draws rankedHeader itself, so the List/Grid and period controls slide away with the page"; bad=1 }
done
calls=$(grep -v 'func rankedHeader' $f | grep -c 'rankedHeader(')
[[ $calls == 1 ]] || { print "FAIL: rankedHeader is drawn $calls times; draw it once above the pager"; bad=1 }
body statsStack | grep -q 'rankedHeader(' || { print "FAIL: rankedHeader is not drawn in statsStack, above the pages"; bad=1 }
body statsStack | awk '/ForEach\(Page.allCases/ { inpages = 1 } inpages && /rankedHeader\(/ { found = 1 } /\.pageSwipeShift\(/ { inpages = 0 } END { exit !found }' && { print "FAIL: rankedHeader is drawn inside the pages' ForEach"; bad=1 }
grep -q 'rankedHeader(layout: shownLayout' $f || { print "FAIL: the List/Grid picker must bind to the shown page's layout (shownLayout)"; bad=1 }
grep -q 'StatsSharedControls(' $f || { print "FAIL: the shared controls must fade only to or from Overview (StatsSharedControls)"; bad=1 }
(( bad )) && exit 1
print "stats-shared-controls: ok"
