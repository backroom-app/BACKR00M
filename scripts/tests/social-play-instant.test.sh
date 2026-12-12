#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
finder=$app/Backend/Create/SocialSongFinder.swift
play=$(awk '/^enum SocialPlay/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Social/SocialSample.swift)
[[ -f $finder ]] || { print "FAIL a friend's song is found by one Backend type, SocialSongFinder ($finder), not inside a view file"; fail=1 }
[[ $play == *'Store<'* || $play == *'ITunesProvider'* || $play == *'LocalSearchIndex'* ]] && { print "FAIL SocialPlay keeps or searches songs itself: the order lives in SocialSongFinder, decided by SocialSongFind (Core)"; fail=1 }
body=$(print -r -- "$play" | awk '/static func play\(_ song: SocialSong\)/ {on=1} on {print} on && /^    }/ {exit}')
[[ $body == *'SocialSongFinder.ready('* && $body == *'StartPlayback.song('* ]] || { print "FAIL a friend's song that is already found starts at once (SocialSongFinder.ready, then StartPlayback.song), with no lookup first"; fail=1 }
warm=$(print -r -- "$play" | awk '/static func warm\(/ {on=1} on {print} on && /^    }/ {exit}')
[[ $warm == *'async'* && $warm == *'await SocialSongFinder.warm('* ]] || { print "FAIL SocialPlay.warm is async and awaits SocialSongFinder.warm, so leaving the profile stops the warm-up after the lookup in flight"; fail=1 }
[[ $warm == *'Task {'* || $warm == *'Task.detached'* ]] && { print "FAIL SocialPlay.warm starts a task of its own, which leaving the profile does not stop"; fail=1 }
page=$(awk '/^struct SocialProfilePage/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Social/SocialProfile.swift)
[[ $page == *'.task(id: profile.favorites.map(\.id)) { await SocialPlay.warm(profile.favorites) }'* ]] || { print "FAIL a profile looks its favorites up as it opens and stops after the lookup in flight when it closes (.task awaiting SocialPlay.warm)"; fail=1 }
if [[ -f $finder ]]; then
  found=$(cat $finder)
  for rule in 'SocialSongFind.ready(' 'SocialSongFind.item(' 'SocialSongFind.chosen(' 'SocialSongFind.warming(' 'limit: SocialSongFind.searchSize' 'drop: { found.invalidate('; do
    [[ $found == *"$rule"* ]] || { print "FAIL SocialSongFinder does not follow the Core rule ($rule)"; fail=1 }
  done
  calls=$(print -r -- "$found" | grep -cE 'SocialSongFind\.(ready|item)\(')
  kept=$(print -r -- "$found" | grep -cE 'SocialSongFind\.(ready|item)\(.*onPhone: onPhone\(.*kept: found\.cached\(')
  [[ $calls -gt 0 && $kept -eq $calls ]] || { print "FAIL each SocialSongFind.ready / .item call is handed the phone's copy and the kept match (onPhone: onPhone(..), kept: found.cached(..)), so a song found once plays from its kept match"; fail=1 }
  [[ $found == *'case .kept'* || $found == *'case .doubted'* || $found == *'SocialSongFind.source('* ]] && { print "FAIL SocialSongFinder picks between the phone, the kept match and a search itself: SocialSongFind.item decides"; fail=1 }
  [[ $found == *'Task.isCancelled'* || $found == *'checkCancellation'* ]] || { print "FAIL SocialSongFinder.warm keeps searching after the profile closes (no cancellation check)"; fail=1 }
  [[ $found == *'Task {'* || $found == *'Task.detached'* ]] && { print "FAIL SocialSongFinder starts a task of its own, which leaving the profile does not stop"; fail=1 }
fi
[[ $fail -eq 0 ]] && print "social-play-instant: ok"
exit $fail
