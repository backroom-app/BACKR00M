#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'let (target|step) = .*(armed \?|pageWidth \* 0\.15 \?)' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/PageSwipeLanding.swift:')
hits+=$(grep -rnE 'PageSwipeLanding\.target\(' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/PageSwipeLanding.swift:')
hits+=$(grep -rnE 'HorizontalPageSwipe\(' AppleMusicReplica --include='*.swift' | while IFS=: read f l rest; do grep -q 'PageSwipeDrag()' "$f" || print -r -- "$f:$l: page swipe without PageSwipeDrag"; done)
hits+=$(grep -rlE 'PageSwipeDrag\(\)' AppleMusicReplica --include='*.swift' | xargs grep -nE 'UIImpactFeedbackGenerator|sensoryFeedback' | grep -vE 'private static let (generator|ticker) = UIImpactFeedbackGenerator' | sed 's/$/ (page swipes use PageSwipeHaptic)/')
hits+=$(grep -rnE '@State private var (dragX|pendingPage|openingDx|dragBase)\b' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Page swipes keep their drag in the shared PageSwipeDrag (it decides where they land and catches pages mid-slide):"; print -r -- "$hits"; exit 1
fi
slides=$(grep -rnE 'spring\(response: 0\.2, dampingFraction: 0\.9\)|spring\(response: 0\.3, dampingFraction: 0\.85\)|exp\(-[^)]*\* 18\)' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$slides" ]]; then
  print -r -- "Page slides and spring-backs use PageSwipeLanding.slide / settle (so a new drag can catch them):"; print -r -- "$slides"; exit 1
fi
