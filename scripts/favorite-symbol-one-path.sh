#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE '"star(\.fill|\.slash|\.slash\.fill)?"' Backroom --include='*.swift' \
  | grep -v '^Backroom/Views/Shared/FavoriteSymbol.swift:' \
  | grep -v '^Backroom/Views/MCUI/' \
  | grep -v '^Backroom/Views/MusicNP/' \
  | grep -v '^Backroom/Views/Trackers/HomeExploreView.swift:[0-9]*: *Image(icon: "star\.fill")$' \
  | grep -v '^Backroom/Views/Onboarding/Tips.swift:' \
  | grep -v '^Backroom/Views/Lyrics/LyricsPane.swift:.*isStarred' \
  | grep -v '^Backroom/Views/Library/LibraryView.swift:.*case .favorites: "star"' \
  | grep -v '^Backroom/Views/Library/FavoritesView.swift:.*Image(icon: "star")')
if [[ -n "$hits" ]]; then
  print -r -- "Favorite stars come only from FavoriteSymbol.state / FavoriteSymbol.action:"; print -r -- "$hits"; exit 1
fi
