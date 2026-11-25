#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'let (target|step) = .*(armed \?|pageWidth \* 0\.15 \?)' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/PageSwipeLanding.swift:')
hits+=$(grep -rnE 'PageSwipeLanding\.target\(' AppleMusicReplica --include='*.swift' | grep -vE '^AppleMusicReplica/Views/(PageSwipeLanding|Tour)\.swift:')
hits+=$(grep -rnE '\.gesture\(HorizontalPageSwipe\(' AppleMusicReplica --include='*.swift' | grep -v 'onChanged: onChanged, onEnded: onEnded' | sed 's/$/ (use .pageSwipe: the whole area catches the swipe, even while a page slides away)/')
hits+=$(grep -rnE '\.pageSwipe\(' AppleMusicReplica --include='*.swift' | while IFS=: read f l rest; do grep -q 'PageSwipeDrag()' "$f" || print -r -- "$f:$l: page swipe without PageSwipeDrag"; done)
hits+=$(grep -rlE 'PageSwipeDrag\(\)' AppleMusicReplica --include='*.swift' | xargs grep -nE 'UIImpactFeedbackGenerator|sensoryFeedback' | grep -vE 'private static let (generator|ticker) = UIImpactFeedbackGenerator' | sed 's/$/ (page swipes use PageSwipeHaptic)/')
hits+=$(grep -rnE '@State private var (dragX|pendingPage|openingDx|dragBase)\b' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Page swipes keep their drag in the shared PageSwipeDrag (it decides where they land and catches pages mid-slide):"; print -r -- "$hits"; exit 1
fi
sideways=$(grep -rnE 'translation\.width|translation\(in: [^)]*\)\.x|predictedEndTranslation\.width' AppleMusicReplica --include='*.swift' | grep -vE '^AppleMusicReplica/Views/(RadioView|QueueListView|SearchView)\.swift:' | while IFS=: read f l rest; do grep -q 'PageSwipeLanding\.target(' "$f" || print -r -- "$f:$l"; done)
if [[ -n "$sideways" ]]; then
  print -r -- "Sideways swipes that switch things decide through PageSwipeDrag or PageSwipeLanding.target (so they can be swung back and forth and cancelled):"; print -r -- "$sideways"; exit 1
fi
driven=$(grep -rnE 'drag\.(ended|changed)\(|withAnimation[^{]*\{[^}]*dragX' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$driven" ]]; then
  print -r -- "Pages that follow the finger move through PageSwipeMotion.grab / release (one frame clock moves the page, its title and its catch point together):"; print -r -- "$driven"; exit 1
fi
slides=$(grep -rnE 'spring\(response: 0\.2, dampingFraction: 0\.9\)|spring\(response: 0\.3, dampingFraction: 0\.85\)|exp\(-[^)]*\* 18\)' AppleMusicReplica/Views/RadioView.swift AppleMusicReplica/Views/SwipePager.swift AppleMusicReplica/Views/LibraryListsView.swift)
if [[ -n "$slides" ]]; then
  print -r -- "Page slides and spring-backs use PageSwipeLanding.slide / settle (so a new drag can catch them):"; print -r -- "$slides"; exit 1
fi
