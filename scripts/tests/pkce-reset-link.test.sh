#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
service=$probe_root/Backroom/Backend/Create/CreateService.swift
links=$probe_root/Backroom/Backend/Create/CreateService+Links.swift
fail=0
reset=$(awk '/    func sendPasswordReset\(to email: String\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
print -r -- "$reset" | grep -q 'noteLinkRequested(for: email, recovery: true)' || { print -r -- "FAIL a password-reset email is not remembered as a reset, and a PKCE link carries no type=recovery, so its link would sign in without asking for the new password"; fail=1 }
exchange=$(awk '/    func exchange\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $links)
print -r -- "$exchange" | grep -q 'pendingLinkIsRecovery()' || { print -r -- "FAIL the code exchange does not read whether the link was a reset (pendingLinkIsRecovery)"; fail=1 }
print -r -- "$exchange" | grep -q 'self.needsNewPassword = true' || { print -r -- "FAIL a reset link no longer opens New Password"; fail=1 }
pending=$(awk '/    func pendingLinkRequest\(\)/ { on = 1 } on { print } on && /^    }$/ { exit }' $links)
print -r -- "$pending" | grep -q 'maxSplits: 2' || { print -r -- "FAIL the saved link request keeps the reset mark inside the email address"; fail=1 }
exit $fail
