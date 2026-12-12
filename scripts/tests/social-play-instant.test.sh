#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
play=$(awk '/^enum SocialPlay/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Social/SocialSample.swift)
[[ $play == *'Store<String, MediaItem>'* ]] || { print "FAIL a friend's song found once is kept (a Store of found songs), so tapping it again never searches Apple's catalog again"; fail=1 }
body=$(print -r -- "$play" | awk '/static func play\(_ song: SocialSong\)/ {on=1} on {print} on && /^    }/ {exit}')
[[ $body == *'StartPlayback.song('* && $body == *'.cached('* ]] || { print "FAIL a friend's song that is already found starts at once (StartPlayback.song with the kept item), with no lookup first"; fail=1 }
[[ $play == *'static func warm('* ]] || { print "FAIL SocialPlay.warm looks songs up before they are tapped"; fail=1 }
page=$(awk '/^struct SocialProfilePage/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Social/SocialProfile.swift)
[[ $page == *'SocialPlay.warm(profile.favorites)'* ]] || { print "FAIL a profile looks its favorites up as it opens (SocialPlay.warm(profile.favorites)), so the first tap plays at once"; fail=1 }
[[ $fail -eq 0 ]] && print "social-play-instant: ok"
exit $fail
