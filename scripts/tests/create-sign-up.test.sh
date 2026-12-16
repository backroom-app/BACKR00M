#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
app=$probe_root/Backroom
create=$app/Views/Create/CreateView.swift
service=$app/Backend/Create/CreateService.swift
fail=0
form=$(awk '/^private struct CreateSignInView/,/^}/' $create)
need() {
  print -r -- "$2" | grep -qE -- "$3" || { print -r -- "FAIL $1"; fail=1 }
}
need "the sign-up screen's errors come from Core's AuthProblem through CreateService.problem, never one generic line (owner, Dec 16: \"Couldn't create account, try again\" for every error)" "$form" 'CreateService\.problem\(for: error'
need "an existing account offers Sign In with the email kept" "$form" 'case \.accountExists:'
need "the password has a show / hide eye button" "$form" 'showPassword\.toggle\(\)'
need "the eye button says what it does to VoiceOver" "$form" 'accessibilityLabel\(showPassword \? "Hide Password" : "Show Password"\)'
need "the live password rule comes from PasswordRule.state" "$form" 'PasswordRule\.state\(password\)'
need "return moves to the next field from AccountFlow.next and submits on the last" "$form" 'AccountFlow\.next\(after:'
need "the form submits only when AccountFlow.canSubmit says so" "$form" 'AccountFlow\.canSubmit\('
need "the main button shows that it is working" "$form" 'Creating Account…'
need "the email field stays the username for password autofill (3b3a4b7ce)" "$form" 'textContentType\(usePassword \? \.username : \.emailAddress\)'
need "a new password is offered Use Strong Password" "$form" 'textContentType\(signingIn \? \.password : \.newPassword\)'
need "sign-up waits for the email code when confirmation is on" "$form" 'case \.confirmEmail: code = \.confirm'
need "Forgot password? opens the reset code" "$form" 'code = \.reset'
need "signing in says who is signed in" "$form" 'Signed in as'
svc=$(cat $service)
need "the server's weak-password reasons are read" "$svc" 'weak_password\?\.reasons'
need "sign-up returns whether it signed in or waits for the email" "$svc" 'func signUp\(email: String, password: String\) async throws -> SignUpReply'
need "a reset code signs in through the recovery verify" "$svc" '"type": "recovery"'
need "the new password is saved on the account" "$svc" '"auth/v1/user", method: "PUT", body: \["password": password\]'
need "a reset link back into the app asks for the new password" "$svc" 'if recovery \{ self\.needsNewPassword = true \}'
need "the new-password sheet opens wherever Create shows" "$(awk '/^struct CreateView: View/,/^}/' $create)" 'needsNewPassword'
if print -r -- "$svc" | grep -q 'static func friendlyMessage'; then
  print -r -- "FAIL auth errors have one mapping, Core's AuthProblem; the old friendlyMessage is gone"
  fail=1
fi
exit $fail
