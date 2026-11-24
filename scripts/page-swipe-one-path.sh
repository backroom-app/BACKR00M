#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'let (target|step) = .*(armed \?|pageWidth \* 0\.15 \?)' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/PageSwipeLanding.swift:')
hits+=$(grep -rnE 'HorizontalPageSwipe\(' AppleMusicReplica --include='*.swift' | while IFS=: read f l rest; do grep -q 'PageSwipeLanding.target' "$f" || print -r -- "$f:$l: page swipe without PageSwipeLanding"; done)
if [[ -n "$hits" ]]; then
  print -r -- "Where a page swipe lands comes only from PageSwipeLanding.target (flicks count):"; print -r -- "$hits"; exit 1
fi
slides=$(grep -rnE 'spring\(response: 0\.2, dampingFraction: 0\.9\)|exp\(-[^)]*\* 18\)' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$slides" ]]; then
  print -r -- "Page slides use PageSwipeLanding.slide / slideProgress:"; print -r -- "$slides"; exit 1
fi
