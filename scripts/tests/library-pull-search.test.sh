#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
view=$app/Views/Library/LibraryView.swift
home=$app/Views/Library/LibraryHome.swift
scroll=$(awk '/private var libraryScroll: some View/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $view)
pull=$(print -r -- "$scroll" | grep -E '^ *\.pullDownToOpen\(' | head -1)
[[ -n $pull ]] || { print "FAIL: $view: the Library page no longer pulls down to open Search (.pullDownToOpen in libraryScroll)"; exit 1 }
indent=${pull%%.*}
bad=0
print -r -- "$scroll" | grep -qxF "${indent}.albumZoomProbe(zoomGrid)" || {
  print "FAIL: $view: pulling down opens Search through zoomGrid.cover, which needs the zoom presenter (.albumZoomProbe(zoomGrid)) on the same content as .pullDownToOpen; an empty Library shows no LibraryHome, so a presenter inside it leaves the pull with nothing to open Search from"
  bad=1
}
if grep -qE '\.albumZoomProbe\(' $home; then
  print "FAIL: $home installs its own zoom presenter; the Library page's one (beside .pullDownToOpen) serves its tiles too"
  bad=1
fi
(( bad )) && exit 1
print "library-pull-search: ok"
