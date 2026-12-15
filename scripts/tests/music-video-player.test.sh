#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=Backroom
fail=0
np=($app/Views/NowPlaying/NowPlayingView*.swift)
video=$app/Views/NowPlaying/MusicVideoScreen.swift
bars=$app/Views/NowPlaying/NowPlayingProgressBars.swift
native=$app/Views/NowPlaying/NativeNowPlaying.swift
pc=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
screen=$(awk '/^enum MusicVideoScreen/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $video)
[[ -n $screen ]] || { print -r -- "FAIL: music videos open through MusicVideoScreen (Views/NowPlaying/MusicVideoScreen.swift)"; fail=1 }
print -r -- "$screen" | grep -q 'AVPlayerViewController()' || { print -r -- "FAIL: a music video opens in the system's own player (AVPlayerViewController)"; fail=1 }
print -r -- "$screen" | grep -q 'modalPresentationStyle = .fullScreen' || { print -r -- "FAIL: the system player opens full screen"; fail=1 }
print -r -- "$screen" | grep -q 'updatesNowPlayingInfoCenter = false' || { print -r -- "FAIL: the system player leaves the lock screen's song info to Backroom"; fail=1 }
grep -q 'MusicVideoScreen.open(videoPlayer)' $np || { print -r -- "FAIL: tapping the music video in Now Playing opens it full screen"; fail=1 }
grep -q 'MusicVideoScreen.follow(videoPlayer)' $np || { print -r -- "FAIL: the full-screen player follows the next video, or closes when a song comes next"; fail=1 }
grep -q 'onLiveScrub?(seconds)' $bars || { print -r -- "FAIL: dragging Now Playing's bar on a music video moves the video under the finger (onLiveScrub)"; fail=1 }
grep -q 'let landing = onLiveScrub == nil ? seconds.rounded() : seconds' $bars || { print -r -- "FAIL: letting go plays from the frame that was shown, not the nearest whole second"; fail=1 }
grep -qF 'onLiveScrub: { player.scrubLive(to: $0) }' $native || { print -r -- "FAIL: Now Playing does not play at the finger while scrubbing songs and music videos"; fail=1 }
live=$(awk '/func scrubLive\(to time: TimeInterval\)/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $pc)
[[ -n $live ]] || { print -r -- "FAIL: PlaybackCoordinator.scrubLive(to:) seeks the video while the finger moves"; fail=1 }
grep -q 'toleranceBefore: .zero, toleranceAfter: .zero' $pc || { print -r -- "FAIL: live scrubbing lands on the exact frame"; fail=1 }
[[ $fail -eq 0 ]] && print "music-video-player: ok"
exit $fail
