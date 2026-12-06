#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'let (target|step) = .*(armed \?|pageWidth \* 0\.15 \?)' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/Shared/PageSwipeLanding.swift:')
hits+=$(grep -rnE 'PageSwipeLanding\.target\(' AppleMusicReplica --include='*.swift' | grep -vE '^AppleMusicReplica/Views/(Shared/PageSwipeLanding|Onboarding/Tour)\.swift:')
hits+=$(grep -rnE '\.gesture\(HorizontalPageSwipe\(' AppleMusicReplica --include='*.swift' | grep -v 'onChanged: onChanged, onEnded: onEnded' | sed 's/$/ (use .pageSwipe: the whole area catches the swipe, even while a page slides away)/')
hits+=$(grep -rnE '\.pageSwipe\(' AppleMusicReplica --include='*.swift' | while IFS=: read f l rest; do grep -qE 'PageSwipe(Drag|State)\(\)' "$f" || print -r -- "$f:$l: page swipe without PageSwipeState"; done)
hits+=$(grep -nE '@State private var [A-Za-z]+ = PageSwipeDrag\(\)|\.offset\(x: [a-z]+\.dragX' AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/HorizontalPageSwipe.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift AppleMusicReplica/Views/Shared/SwipePager.swift AppleMusicReplica/Views/Library/LibraryListsView.swift | sed 's/$/ (keep the drag in PageSwipeState and move pages with .pageSwipeShift, so a swipe moves the pages without rebuilding them)/')
hits+=$(grep -rlE 'PageSwipeDrag\(\)' AppleMusicReplica --include='*.swift' | xargs grep -nE 'UIImpactFeedbackGenerator|sensoryFeedback' | grep -vE 'private static let (generator|ticker) = UIImpactFeedbackGenerator' | sed 's/$/ (page swipes use PageSwipeHaptic)/')
hits+=$(grep -rnE '@State private var (dragX|pendingPage|openingDx|dragBase)\b' AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/HorizontalPageSwipe.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift AppleMusicReplica/Views/Shared/SwipePager.swift AppleMusicReplica/Views/Library/LibraryListsView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Page swipes keep their drag in the shared PageSwipeDrag (it decides where they land and catches pages mid-slide):"; print -r -- "$hits"; exit 1
fi
pans=$(find AppleMusicReplica -name '*.swift' -exec awk '
  match($0, /let [A-Za-z_][A-Za-z0-9_]* = [A-Za-z_][A-Za-z0-9_.]*\.translation\(in: /) { s = substr($0, RSTART + 4); sub(/ =.*/, "", s); names[FILENAME, s] = 1 }
  { for (k in names) { split(k, p, SUBSEP); if (p[1] == FILENAME && index($0, p[2] ".x")) { print FILENAME ":" FNR; break } } }
' {} +)
sideways=$({ grep -rnE 'translation\.width|translation\(in: [^)]*\)\.x|predictedEndTranslation\.width' AppleMusicReplica --include='*.swift' | cut -d: -f1,2; print -r -- "$pans"; } | grep -vE '^AppleMusicReplica/Views/(Stats/HorizontalPageSwipe|NowPlaying/UpNextList|Search/SearchView)\.swift:' | grep . | sort -u | while IFS=: read f l; do
  if [[ $f == AppleMusicReplica/Views/MCUIHost/MCUIMount.swift ]] && awk -v l="$l" '/^@MainActor final class MCUIMiniSwipe[: ]/ { s = NR } s && !e && NR > s && /^}/ { e = NR } END { exit !(s && l > s && (!e || l < e)) }' "$f"; then continue; fi
  grep -q 'PageSwipeLanding\.target(' "$f" || print -r -- "$f:$l"
done)
if [[ -n "$sideways" ]]; then
  print -r -- "Sideways swipes that switch things decide through PageSwipeDrag or PageSwipeLanding.target (so they can be swung back and forth and cancelled):"; print -r -- "$sideways"; exit 1
fi
driven=$(awk '/^final class PageSwipeState/ { inside = 1 } inside && /^}/ { inside = 0; next } !inside && /drag\.(ended|changed)\(|withAnimation[^{]*\{[^}]*dragX/ { print FILENAME ":" FNR ": " $0 }' AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/HorizontalPageSwipe.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift AppleMusicReplica/Views/Shared/SwipePager.swift AppleMusicReplica/Views/Library/LibraryListsView.swift)
if [[ -n "$driven" ]]; then
  print -r -- "Pages that follow the finger move through PageSwipeState.grab / release (one frame clock moves the page, its title and its catch point together):"; print -r -- "$driven"; exit 1
fi
slides=$(grep -rnE 'spring\(response: 0\.2, dampingFraction: 0\.9\)|spring\(response: 0\.3, dampingFraction: 0\.85\)|exp\(-[^)]*\* 18\)' AppleMusicReplica/Views/Stats/RadioView.swift AppleMusicReplica/Views/Stats/HorizontalPageSwipe.swift AppleMusicReplica/Views/Stats/StatsPageDots.swift AppleMusicReplica/Views/Shared/SwipePager.swift AppleMusicReplica/Views/Library/LibraryListsView.swift)
if [[ -n "$slides" ]]; then
  print -r -- "Page slides and spring-backs use PageSwipeLanding.slide / settle (so a new drag can catch them):"; print -r -- "$slides"; exit 1
fi
