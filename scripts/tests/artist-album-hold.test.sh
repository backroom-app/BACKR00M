#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
unheld() {
  awk 'FNR == 1 { if (want > 0) print where; want = 0 }
    /(VersionsPage\(album:|ShelfPager\.opening\()/ && !/navigationDestination/ { if (want > 0) print where; want = 5; where = FILENAME ":" FNR ": " $0 }
    want > 0 && /\.albumHoldMenu\(/ { want = 0 }
    want > 0 { want--; if (want == 0) print where }
    END { if (want > 0) print where }' "$@"
}
cat > $tmpdir/Bad.swift <<'SWIFT'
            NavigationLink { ShelfPager.opening(.album(album), in: shelf) } label: {
                railCard(album)
            }
            .buttonStyle(.plain)
SWIFT
cat > $tmpdir/Good.swift <<'SWIFT'
            NavigationLink { ShelfPager.opening(.album(album), in: shelf) } label: {
                railCard(album)
            }
            .buttonStyle(.plain)
            .albumHoldMenu(album)
SWIFT
[[ -n $(unheld $tmpdir/Bad.swift) ]] || { print "the check misses an album card with no hold menu"; fail=1 }
[[ -z $(unheld $tmpdir/Good.swift) ]] || { print "the check flags an album card that has its hold menu"; fail=1 }
pages=(Backroom/Views/Artist/*.swift Backroom/Views/Library/LocalArtistCatalogView.swift)
missing=$(unheld $pages)
[[ -n $missing ]] && { print -r -- "Albums on artist pages can't be held (owner, Dec 11: they get the shared album menu, .albumHoldMenu):"; print -r -- "$missing"; fail=1 }
era=$(sed -n '/private func eraSectionView/,/^    }$/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
print -r -- "$era" | grep -q '\.albumHoldMenu(' || { print "albums in the artist See All can't be held"; fail=1 }
plays=$(cat Backroom/Views/Artist/*.swift | grep -c 'MusicVideoPlayer\.play(')
held=$(cat Backroom/Views/Artist/*.swift | grep -c '\.videoHoldMenu(')
(( held >= plays )) || { print "Music videos on artist pages and their See All can't be held (owner, Dec 12): each video card takes .videoHoldMenu ($held of $plays)"; fail=1 }
exit $fail
