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
  wiring=$(python3 - $finder <<'EOF'
import re, sys
f = open(sys.argv[1]).read()
def body(name):
    m = re.search(r"\n    static func " + re.escape(name) + r"\(.*?\) (?:async )?-> MediaItem\? \{\n(.*?)\n    \}\n", f, re.S)
    return m.group(1).strip() if m else None
if "\nextension Store: SocialSongFind.Shelf where Key == String, Value == MediaItem {}\n" not in f:
    print("the kept matches are not the shared Store itself (extension Store: SocialSongFind.Shelf ... {}, with nothing of its own)")
if body("ready") != "SocialSongFind.ready(song, phone: LocalSearchIndex.shared.songs, shelf: found)":
    print("SocialSongFinder.ready does not hand SocialSongFind the phone's songs and the kept matches as they are (Core reads the match under its own key)")
if body("item") != "await SocialSongFind.item(song, phone: LocalSearchIndex.shared.songs, shelf: found, search: ITunesProvider().search)":
    print("SocialSongFinder.item does not hand SocialSongFind the phone's songs, the kept matches and the catalog search as they are")
if re.search(r"\bfound\.", f):
    print("SocialSongFinder reads or writes the kept matches itself (found.<name>): SocialSongFind does, under its own key")
warm = re.search(r"static func warm\(.*?\n    \}\n", f, re.S)
if not warm or "SocialSongFind.warming(" not in warm.group(0) or "guard !Task.isCancelled else { return }" not in warm.group(0):
    print("SocialSongFinder.warm does not take its songs from SocialSongFind.warming or keeps searching after the profile closes")
if "Task {" in f or "Task.detached" in f:
    print("SocialSongFinder starts a task of its own, which leaving the profile does not stop")
EOF
)
  [[ -z $wiring ]] || { print -r -- "FAIL $wiring"; fail=1 }
fi
[[ $fail -eq 0 ]] && print "social-play-instant: ok"
exit $fail
