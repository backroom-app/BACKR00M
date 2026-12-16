#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
social=$app/Views/Social/SocialProfile.swift
store=$app/Backend/Library/PlayHistoryStore.swift
service=$app/Backend/Create/CreateService+Social.swift
record=$(awk '/    func record\(_ item: MediaItem,/,/^    }$/' $store)
print -r -- "$record" | grep -qF 'recorded.send(entry)' || { print -r -- "FAIL PlayHistoryStore.record does not announce the play it saved"; fail=1 }
share=$(awk '/    static func sharePlay\(_ entry: PlayHistoryEntry\) \{/,/^    }$/' $social)
print -r -- "$share" | grep -qF 'guard let row = PlayShare.row(sharing: sharingOn, ghost: ghostOn, signedIn: account.socialUserID != nil,' \
  || { print -r -- "FAIL a play is sent without PlayShare.row deciding from Share What I'm Playing, ghost mode and sign-in (PlayShareTests: off sends nothing)"; fail=1 }
print -r -- "$share" | grep -qF 'else { return }' || { print -r -- "FAIL sharePlay does not stop when PlayShare.row gives nothing"; fail=1 }
grep -qF 'playWatch = PlayHistoryStore.shared.recorded' $social || { print -r -- "FAIL SocialListening does not follow recorded plays"; fail=1 }
callers=$(grep -rn 'sharePlay(' $app --include='*.swift' | grep -v 'func sharePlay(' | grep -vF 'sink { sharePlay($0) }' | grep -vF 'try? await account.sharePlay(row)')
[[ -z $callers ]] || { print -r -- "FAIL plays are sent from another place, past PlayShare.row:"; print -r -- "$callers"; fail=1 }
grep -rn '"rest/v1/plays' $app --include='*.swift' | grep -v "^$service:" | grep -q . && { print -r -- "FAIL the plays table is written outside CreateService.sharePlay"; fail=1 }
upload=$(awk '/    func sharePlay\(_ play: PlayShare.Row\) async throws \{/,/^    }$/' $service)
print -r -- "$upload" | grep -qF '"local_hour": play.localHour' || { print -r -- "FAIL a sent play leaves out its local hour (Night Owl / Early Bird)"; fail=1 }
exit $fail
