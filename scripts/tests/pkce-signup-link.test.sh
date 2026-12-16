#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
service=$probe_root/Backroom/Backend/Create/CreateService.swift
fail=0
signup=$(awk '/    func signUp\(email: String, password: String\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
[[ -n $signup ]] || { print -r -- "FAIL signUp not found"; exit 1 }
print -r -- "$signup" | grep -q 'body: linkBody(\["email": email, "password": password\])' || { print -r -- "FAIL sign-up's confirmation link has no code challenge, so with PKCE links (which refuse tokens in the address) the Confirm email link can never sign in"; fail=1 }
exit $fail
