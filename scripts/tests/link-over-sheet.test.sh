#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
fail=0
closer=$app/Views/Shared/PresentedSheets.swift
body=$(awk '/^enum PresentedSheets/,/^}/' $closer 2>/dev/null)
if [[ -z $body ]] \
  || ! print -r -- "$body" | grep -q 'static func close(then next: @escaping @MainActor () -> Void)' \
  || ! print -r -- "$body" | grep -q 'UIApplication.shared.appKeyWindow?.rootViewController' \
  || ! print -r -- "$body" | grep -q 'root.presentedViewController, !shown.isBeingDismissed' \
  || ! print -r -- "$body" | grep -q 'root.dismiss(animated: true) { next() }'; then
  print -r -- "FAIL every sheet over the app closes through one PresentedSheets.close(then:) (Views/Shared/PresentedSheets.swift): it dismisses what the root shows and runs the next step when the sheet is gone, never after a fixed wait"
  fail=1
fi
opener=$(awk '/^final class SocialLinkOpener/,/^}/' $app/Views/Social/SocialProfileCode.swift)
profile=$(print -r -- "$opener" | awk '/profileID\(from: url\)/,/return true/')
if ! print -r -- "$profile" | grep -q 'PresentedSheets.close {' \
  || ! print -r -- "$profile" | awk '/PresentedSheets.close \{/ { inside = 1 } inside && /SocialRoute.shared.open\(\.link\(id\)\)/ { found = 1 } END { exit !found }'; then
  print -r -- "FAIL a profile link (backroom://u/...) opened while a sheet is up closes the sheet first and opens the profile once it is gone (TODO: a link opened while another sheet is up did not show)"
  fail=1
fi
if ! print -r -- "$opener" | grep -q 'Toast.show("Couldn'"'"'t find this song.")' \
  || print -r -- "$opener" | grep -q 'songMissing' \
  || grep -q 'SocialLinkAlert' $app/Views/Social/SocialProfileCode.swift $app/App/BackroomApp.swift; then
  print -r -- "FAIL a song link Apple doesn't have says Couldn't find this song. in the shared toast, which shows over any open sheet, never an alert on the app's root that a sheet hides"
  fail=1
fi
exit $fail
