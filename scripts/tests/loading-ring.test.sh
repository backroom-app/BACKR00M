#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
core=$app/Core/Shared/LoadingRing.swift
view=$app/Views/Shared/LoadingRingView.swift
[[ -f $core ]] || { print -r -- "FAIL: the loader is not the glass ring: its spin, lean and turn should come from $core (owner, Dec 12: it spins flat like a pinwheel while it turns in 3D, in glass; the motion checks are Tests/BackroomCoreTests/LoadingRingTests.swift)"; fail=1 }
if [[ ! -f $view ]]; then
  print -r -- "FAIL: no shared glass ring view ($view)"; fail=1
else
  ring=$(awk '/^struct LoadingRingView/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $view)
  print -r -- "$ring" | grep -qF 'TimelineView(.animation) { timeline in' && print -r -- "$ring" | grep -qF 'let shape = LoadingRing.transform(on: timeline.date, side: side)' || { print -r -- "FAIL: LoadingRingView is not drawn from the one Core value, LoadingRing.transform(on: timeline.date, side: side), on every frame's own time (review c, tests-4)"; fail=1 }
  [[ $(print -r -- "$ring" | grep -c 'LoadingRing\.transform') == 1 ]] || { print -r -- "FAIL: LoadingRingView reads LoadingRing.transform once, with the frame's date"; fail=1 }
  print -r -- "$ring" | grep -qF '.transformEffect(CGAffineTransform(a: shape.a, b: shape.b, c: shape.c, d: shape.d, tx: shape.tx, ty: shape.ty))' || { print -r -- "FAIL: LoadingRingView does not apply LoadingRing.transform whole (transformEffect with all six values)"; fail=1 }
  print -r -- "$ring" | grep -nE 'rotationEffect|rotation3DEffect|scaleEffect|offset\(|projectionEffect' && { print -r -- "FAIL: LoadingRingView moves the ring by its own effects: its spin, lean and turn come only from LoadingRing.transform"; fail=1 }
  print -r -- "$ring" | grep -qF 'LoadingRing.glass' || grep -qF 'LoadingRing.glass' $view || { print -r -- "FAIL: the ring's glass light does not come from LoadingRing.glass"; fail=1 }
  grep -n 'glassEffect' $view && { print -r -- "FAIL: a glassEffect under the ring's transformEffect does not follow the ring: iOS draws it as a second, bigger ring around the turning one (owner, Dec 16: 'there's two glass rings ... a small one, which I'm really liking, and there's this big one'); the ring's glass look is drawn (LoadingRing.glass light and rims)"; fail=1 }
fi
old=$(grep -rln 'DotRingLoader\|DotRing\.' $app --include='*.swift')
[[ -n $old ]] && { print -r -- "FAIL: the old dot ring is still drawn:"; print -r -- "$old"; fail=1 }
bar=$(awk '/^private struct PopupBarButtons/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $app/Views/NowPlaying/PopupBar.swift)
print -r -- "$bar" | grep -qE 'LoadingRingView|loading' && { print -r -- "FAIL: the music bar's buttons change while a song loads: play/pause and forward stay plain buttons, the ring goes on the art"; fail=1 }
grep -q 'MiniBarLoading.install(on: bar)' $app/App/ContentView.swift || { print -r -- "FAIL: the music bar's art does not get the loading ring (MiniBarLoading.install in the bar customizer)"; fail=1 }
mini=$(awk '/^enum MiniBarLoading/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $app/Views/NowPlaying/PopupBar.swift)
print -r -- "$mini" | grep -qF 'bar.imageView' || { print -r -- "FAIL: the music bar's loading ring does not sit on the bar's art (bar.imageView)"; fail=1 }
print -r -- "$mini" | grep -qF '.songLoadingOfTappedSong()' || { print -r -- "FAIL: the music bar's loading ring does not come from the shared songLoading piece"; fail=1 }
if grep -n 'ProgressView' $app/Views/NowPlaying/PopupBar.swift; then print -r -- "FAIL: no other spinner in the music bar: LoadingRingView only"; fail=1; fi
if [[ -f $view ]]; then
  mark=$(awk '/^(private )?struct (SongLoadingMark|FittedLoadingRing)[^A-Za-z]/ { inside = 1 } inside { print } inside && /^}$/ { inside = 0 }' $view)
  [[ -n $mark ]] || { print -r -- "FAIL: the songLoading piece (SongLoadingMark) is not next to the ring in $view"; fail=1 }
  print -r -- "$mark" | grep -qE 'Circle\(\)\.fill|\.background\(' && { print -r -- "FAIL: the loading ring has a shaded circle behind it: the ring shows on its own"; fail=1 }
  print -r -- "$mark" | grep -qF 'Design.Shared.loadingRingShare' || { print -r -- "FAIL: the ring's size on a picture is not one share of the picture (Design.Shared.loadingRingShare)"; fail=1 }
fi
pc=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
grep -q 'var loadingTrackID: String? { SongLoading.shared.song?.id }' $pc || { print -r -- "FAIL: PlaybackCoordinator.loadingTrackID is not read from the shared SongLoading state"; fail=1 }
grep -q 'publisher(for: \\.timeControlStatus)' $pc || { print -r -- "FAIL: loading ends when the new song is really playing (timeControlStatus becomes .playing)"; fail=1 }
[[ $fail -eq 0 ]] && print "loading-ring: ok"
exit $fail
