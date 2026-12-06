#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE '"star(\.fill|\.slash|\.slash\.fill)?"' AppleMusicReplica --include='*.swift' \
  | grep -v '^AppleMusicReplica/Views/Shared/FavoriteSymbol.swift:' \
  | grep -v '^AppleMusicReplica/Views/MCUI/' \
  | grep -v '^AppleMusicReplica/Views/Trackers/HomeExploreView.swift:[0-9]*: *Image(systemName: "star\.fill")$' \
  | grep -v '^AppleMusicReplica/Views/Onboarding/Tips.swift:' \
  | grep -v '^AppleMusicReplica/Views/Lyrics/LyricsPane.swift:.*isStarred' \
  | grep -v '^AppleMusicReplica/Views/Library/LibraryView.swift:.*case .favorites: "star"' \
  | grep -v '^AppleMusicReplica/Views/Library/FavoritesView.swift:.*Image(systemName: "star")')
if [[ -n "$hits" ]]; then
  print -r -- "Favorite stars come only from FavoriteSymbol.state / FavoriteSymbol.action:"; print -r -- "$hits"; exit 1
fi
