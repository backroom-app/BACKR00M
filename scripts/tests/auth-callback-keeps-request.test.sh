#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
service=$probe_root/Backroom/Backend/Create/CreateService.swift
app=$probe_root/Backroom/App/BackroomApp.swift
fail=0
body=$(awk '/func handleCallback\(_ url: URL\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
[[ -n $body ]] || { print -r -- "FAIL handleCallback not found in $service"; exit 1 }
tokens=$(print -r -- "$body" | grep -n 'v("access_token")' | head -1 | cut -d: -f1)
take=$(print -r -- "$body" | grep -n 'takeLinkRequest()' | head -1 | cut -d: -f1)
[[ -n $tokens && -n $take ]] || { print -r -- "FAIL handleCallback reads no access_token or takes no link request"; fail=1 }
if [[ -n $tokens && -n $take ]] && (( take < tokens )); then
  print -r -- "FAIL a backroom://auth-callback with no tokens (any web page or app can open one) throws away the sign-in the user asked for: take the link request only once the link carries tokens"
  fail=1
fi
print -r -- "$body" | grep -q 'pendingLinkRequest()' || { print -r -- "FAIL handleCallback checks the pending request without taking it (pendingLinkRequest)"; fail=1 }
handler=$(awk '/\.onOpenURL \{ url in/ { on = 1 } on { print } on && /^                }$/ { exit }' $app)
print -r -- "$handler" | grep -q 'AppRouter.shared.tab = .create' || { print -r -- "FAIL the sign-in link no longer opens Create"; fail=1 }
if print -r -- "$handler" | grep -B2 'AppRouter.shared.tab = .create' | grep -q 'guard url.scheme == "backroom" else { return }$'; then
  print -r -- "FAIL every backroom:// address switches to the Create tab: switch only for auth-callback"
  fail=1
fi
print -r -- "$handler" | grep -q 'CreateService.isCallback(url)' || { print -r -- "FAIL the tab switch is not tied to CreateService.isCallback(url)"; fail=1 }
exit $fail
