#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
service=$probe_root/Backroom/Backend/Create/CreateService.swift
links=$probe_root/Backroom/Backend/Create/CreateService+Links.swift
fail=0
grep -q 'static let pkceLinks = true' $links || { print -r -- "FAIL email sign-in links still carry the account's tokens in the backroom:// address, which another app that claims the scheme can catch (owner, Dec 16: switch to PKCE): CreateService.pkceLinks = true"; fail=1 }
callback=$(awk '/    func handleCallback\(_ url: URL\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
print -r -- "$callback" | grep -q 'tokensInLink: v("access_token") != nil || v("refresh_token") != nil' || { print -r -- "FAIL a link that carries an access or a refresh token is not refused"; fail=1 }
exchange=$(awk '/    func exchange\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $links)
print -r -- "$exchange" | grep -q 'guard let code, !tokensInLink else' || { print -r -- "FAIL the exchange takes a link with no code or with tokens"; fail=1 }
print -r -- "$exchange" | grep -q '"auth/v1/token?grant_type=pkce"' || { print -r -- "FAIL the link's code is not exchanged at auth/v1/token?grant_type=pkce"; fail=1 }
print -r -- "$exchange" | grep -q '"code_verifier": verifier' || { print -r -- "FAIL the exchange does not send the verifier kept on this phone"; fail=1 }
for call in 'auth/v1/otp?redirect_to' 'auth/v1/recover?redirect_to'; do
  grep -F "$call" $service | grep -q 'linkBody(' || { print -r -- "FAIL $call does not send the code challenge (linkBody)"; fail=1 }
done
exit $fail
