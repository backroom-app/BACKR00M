#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
unheld() {
  awk 'FNR == 1 { if (want > 0) print where; want = 0 }
    /(VersionsPage\(album:|ShelfPager\.opening\()/ && !/(navigationDestination|pageDestination)/ { if (want > 0) print where; want = 5; where = FILENAME ":" FNR ": " $0 }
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
unheldVideos() {
  awk 'FNR == 1 { if (want > 0) print where; want = 0 }
    /MusicVideoPlayer\.play\(/ { if (want > 0) print where; want = 6; where = FILENAME ":" FNR ": " $0; next }
    want > 0 && /\.videoHoldMenu\(/ { want = 0 }
    want > 0 { want--; if (want == 0) print where }
    END { if (want > 0) print where }' "$@"
}
cat > $tmpdir/BadVideo.swift <<'SWIFT'
            Button { Task { await MusicVideoPlayer.play(id: id) } } label: { art }
                .buttonStyle(.plain)
            Button { Task { await MusicVideoPlayer.play(id: other) } } label: { art }
                .videoHoldMenu(id: other, title: card.title, artist: artist.name)
                .videoHoldMenu(id: other, title: card.title, artist: artist.name)
SWIFT
[[ -n $(unheldVideos $tmpdir/BadVideo.swift) ]] || { print "the check misses a video card with no hold menu next to one with two"; fail=1 }
videos=$(unheldVideos Backroom/Views/Artist/*.swift)
[[ -n $videos ]] && { print -r -- "Music videos on artist pages and their See All can't be held (owner, Dec 12): each video card takes .videoHoldMenu:"; print -r -- "$videos"; fail=1 }
menu=$(awk '/func videoHoldMenu/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Views/Shared/VideoHoldMenu.swift)
[[ $menu == *'ShareLink('* || $menu != *'ShareKit.'* || $menu != *'"Share…"'* ]] && { print "A video's Share is the app's one Share… (ShareKit), like every other hold menu (review K5)"; fail=1 }
exit $fail
