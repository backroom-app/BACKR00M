#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
social=$app/Views/Social
fail=0
if grep -rqn 'Coming in a later build\|SocialSoon\|socialSoonSheet' $social; then
  print -r -- "FAIL Social menus do what they say: no 'Coming in a later build' sheet (owner, Dec 15: Report still said coming in a later build)"
  fail=1
fi
store=$social/SocialReportStore.swift
if [[ ! -f $store ]] || ! grep -q 'SocialReports.adding(' $store || ! grep -q 'SavedFile<\[SocialReport\]>' $store; then
  print -r -- "FAIL a report is filed once (SocialReports.adding, keyed by what was reported) and kept in Social Reports.json until it can be sent"
  fail=1
fi
grep -q 'SocialReportMenu(person: note.person' $social/SocialView.swift || { print -r -- "FAIL holding a friend's note offers Report"; fail=1 }
grep -q 'SocialReportMenu(person: profile.person' $social/SocialProfile.swift || { print -r -- "FAIL a profile's ••• offers Report"; fail=1 }
if ! grep -q 'reports.hides(\$0.person)' $social/SocialView.swift; then
  print -r -- "FAIL someone you reported is hidden from your Social (notes and chats)"
  fail=1
fi
send=$(awk '/    func send\(\) async \{/,/^    \}/' $store)
if ! print -r -- "$send" | grep -q 'SocialReports.unsent(reports)' || ! print -r -- "$send" | grep -q 'SocialReports.call(for: report)' \
  || ! print -r -- "$send" | grep -q 'try await service.report(call)' || ! print -r -- "$send" | grep -q 'SocialReports.marking(sent: sent, in: reports)' \
  || ! print -r -- "$send" | grep -q 'Self.file.save(next)'; then
  print -r -- "FAIL saved reports are sent to the server (report_person through CreateService.report), each marked sent and saved once the server has it, so it is never sent twice"
  fail=1
fi
if ! awk '/    func report\(_ person: SocialPerson/,/^    \}/' $store | grep -q 'Task { await send() }' \
  || ! grep -q 'task(id: account.socialUserID) { await SocialReportStore.shared.send() }' $social/SocialView.swift; then
  print -r -- "FAIL a report goes out as soon as it is made, and one that could not go out (offline, signed out) is sent again when Social shows"
  fail=1
fi
if ! grep -q 'title: note.song.title, artist: note.song.artist)' $social/SocialView.swift; then
  print -r -- "FAIL a report about a friend's note carries the note's song, so the server knows what was reported"
  fail=1
fi
if ! grep -q 'rpc("report_person"' $app/Backend/Create/CreateService.swift; then
  print -r -- "FAIL CreateService files a person or note report through the report_person function (migration 20261215210100)"
  fail=1
fi
exit $fail
