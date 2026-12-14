#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
mosaic=$(awk '/^struct MosaicArtworkView/,/^}/' Backroom/Views/Library/PlaylistsView.swift)
if ! print -r -- "$mosaic" | grep -q '\.animatedCover(album: animates ? item.albumTitle : nil, artist: item.coverArtist, side: side, fit: \.cell)'; then
  print -r -- "FAIL every cover in a playlist or Favorites picture (one or four) plays its album's moving cover through the album page's .animatedCover (owner, Dec 14)"
  fail=1
fi
if print -r -- "$mosaic" | grep -qE 'LoopingVideoView|FrameVideoView|AVPlayer'; then
  print -r -- "FAIL the playlist picture draws no video of its own; .animatedCover does"
  fail=1
fi
for n in 'case 0, 1:' 'case 2:' 'case 3:' 'default:'; do
  print -r -- "$mosaic" | grep -qF -- "$n" || { print -r -- "FAIL the one-to-four layout is kept ($n)"; fail=1 }
done
exit $fail
